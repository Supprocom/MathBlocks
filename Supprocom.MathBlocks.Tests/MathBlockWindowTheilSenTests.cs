using System.Globalization;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.theil-sen-slope samples pairs at eight fixed distances across each window (all pairs up to width nine).
/// These tests verify exactness through width nine, overflow and non-finite handling, window independence, zero per-row
/// allocation, scratch sizing, and largest error against the exact source.
/// </summary>
public sealed class MathBlockWindowTheilSenTests(ITestOutputHelper output)
{
    private const string Source = "statistics.theil-sen-slope";
    private const float Sentinel = -7f;

    /// <summary>Up to width nine every pair distance is sampled, so every row equals the exact source numerically.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    [InlineData(4)]
    [InlineData(5)]
    [InlineData(6)]
    [InlineData(7)]
    [InlineData(8)]
    [InlineData(9)]
    [InlineData(10)]
    public void RowsUpToWidthNineMatchTheExactSource(int kind)
    {
        var form = Form(Source);
        var validity = Validity(Source);
        for (var width = 1; width <= 9; width++)
        {
            var (x, y) = Data(kind, width + 300, 29 + width);
            MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width)];
            var values = form.Evaluate([.. inputs, MathBlockValue.Scalar(Sentinel)]).AsVector();
            var valid = validity.Evaluate(inputs).AsBooleanVector();
            var windowX = new float[width];
            var windowY = new float[width];
            for (var row = width - 1; row < x.Length; row++)
            {
                x.AsSpan(row - width + 1, width).CopyTo(windowX);
                y.AsSpan(row - width + 1, width).CopyTo(windowY);
                var exact = MathBlockStatistics.TheilSenSlope(windowX, windowY);
                var isValid = float.IsFinite(exact);
                var expected = isValid ? exact : Sentinel;
                Assert.True(
                    isValid == valid[row] && (isValid ? values[row] == expected : BitConverter.SingleToInt32Bits(values[row]) == BitConverter.SingleToInt32Bits(Sentinel)),
                    string.Create(CultureInfo.InvariantCulture, $"data {kind} w={width} row {row}: {values[row]:G9} {valid[row]}, exact {expected:G9} {isValid}."));
            }
        }
    }

    /// <summary>On short dyadic inputs up to width nine, every row matches the exact infinite-precision reference bit for bit.</summary>
    [Fact]
    public void DyadicRowsUpToWidthNineMatchTheExactReference()
    {
        var random = new Random(17);
        for (var width = 2; width <= 9; width++)
        {
            var x = new float[width + 200];
            var y = new float[x.Length];
            for (var row = 0; row < x.Length; row++)
            {
                x[row] = row + (random.Next(2) * 0.5f);
                y[row] = (random.Next(9) - 4) * 0.25f;
            }

            MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width)];
            var values = Form(Source).Evaluate([.. inputs, MathBlockValue.Scalar(Sentinel)]).AsVector();
            var valid = Validity(Source).Evaluate(inputs).AsBooleanVector();
            for (var row = width - 1; row < x.Length; row++)
            {
                var exact = MathBlockTheilSenReference.Window(x.AsSpan(row - width + 1, width), y.AsSpan(row - width + 1, width));
                Assert.Equal(exact.Valid, valid[row]);
                Assert.Equal(
                    BitConverter.SingleToInt32Bits(exact.Valid ? exact.Value : Sentinel),
                    BitConverter.SingleToInt32Bits(values[row]));
            }
        }
    }

    /// <summary>Checks windows with slopes that overflow to infinity are invalid and windows after the pair leaves recover.</summary>
    [Fact]
    public void ASlopeThatOverflowsInvalidatesItsWindows()
    {
        foreach (var width in new[] { 2, 3, 12, 89 })
        {
            var x = new float[width + 300];
            var y = new float[x.Length];
            for (var row = 0; row < x.Length; row++)
            {
                x[row] = row & 1;
                y[row] = row % 5;
            }

            // Force an odd peak index so an odd lag pairs it with an even index where x is 0, guaranteeing overflow.
            var peak = width + 100;
            peak += (peak & 1) == 0 ? 1 : 0;
            x[peak] = MathF.ScaleB(1f, -100);
            y[peak] = MathF.ScaleB(1f, 100);

            MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width)];
            var values = Form(Source).Evaluate([.. inputs, MathBlockValue.Scalar(Sentinel)]).AsVector();
            var valid = Validity(Source).Evaluate(inputs).AsBooleanVector();
            for (var row = width - 1; row < x.Length; row++)
            {
                var hasPeak = peak >= row - width + 1 && peak <= row;
                Assert.Equal(!hasPeak, valid[row]);
                if (hasPeak)
                    Assert.Equal(BitConverter.SingleToInt32Bits(Sentinel), BitConverter.SingleToInt32Bits(values[row]));
                else
                    Assert.True(float.IsFinite(values[row]));
            }
        }
    }

    /// <summary>Checks non-finite values entering and leaving the core mark their windows invalid and match isolated windows once finite.</summary>
    [Fact]
    public unsafe void NonFiniteValuesEnterAndLeaveTheWindow()
    {
        const int Width = 12;
        var (x, y) = Data(0, 200, 7);
        x[40] = float.NaN;
        y[80] = float.PositiveInfinity;
        x[120] = float.NegativeInfinity;
        y[121] = float.NaN;
        var (method, scratchValues) = Core();
        var scratch = new float[scratchValues(Width)];
        var value = new float[1];
        var isolatedValue = new float[1];
        fixed (float* first = x)
        fixed (float* second = y)
        fixed (float* buffer = scratch)
        fixed (float* result = value)
        fixed (float* isolated = isolatedValue)
        {
            for (var end = Width - 1; end < x.Length; end++)
            {
                var computed = (bool)method.Invoke(
                    null, [(IntPtr)first, (IntPtr)second, end, Width, (IntPtr)buffer, (IntPtr)result])!;
                var finite = true;
                for (var index = end - Width + 1; index <= end; index++)
                    finite &= float.IsFinite(x[index]) && float.IsFinite(y[index]);
                Assert.Equal(finite, computed);
                if (finite)
                {
                    var aloneX = x.AsSpan(end - Width + 1, Width).ToArray();
                    var aloneY = y.AsSpan(end - Width + 1, Width).ToArray();
                    fixed (float* ax = aloneX)
                    fixed (float* ay = aloneY)
                    {
                        var aloneComputed = (bool)method.Invoke(
                            null, [(IntPtr)ax, (IntPtr)ay, Width - 1, Width, (IntPtr)buffer, (IntPtr)isolated])!;
                        Assert.True(aloneComputed);
                        Assert.Equal(BitConverter.SingleToInt32Bits(isolatedValue[0]), BitConverter.SingleToInt32Bits(value[0]));
                    }
                }
            }
        }
    }

    /// <summary>Verifies the scratch formula is exact up to width nine and linear (5 * width) above it.</summary>
    [Fact]
    public void ScratchValuesMatchTheExpectedFormula()
    {
        var (_, scratchValues) = Core();
        Assert.Equal(0L, scratchValues(1));
        for (var width = 2; width <= 9; width++)
            Assert.Equal((long)width * (width - 1) / 2, scratchValues(width));
        for (var width = 10; width <= 500; width++)
            Assert.Equal(5L * width, scratchValues(width));
        Assert.Equal(1_000_000L, scratchValues(200_000));
        Assert.Equal(4_194_300L, scratchValues(838_860));
    }

    /// <summary>Verifies all four contract CoreCLR overloads match the window form and allocate nothing per row beyond the output buffer.</summary>
    [Fact]
    public void ContractOverloadsMatchTheFormAndAllocateNothingPerRow()
    {
        var contract = MathBlockCudaDeviceModule.GetOperation($"window.{Source}@2");
        var form = Form(Source);
        var (x, y) = Data(1, 256, 53);
        MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(24), MathBlockValue.Scalar(Sentinel)];
        var expected = form.Evaluate(inputs).AsVector();
        var spanOut = new float[x.Length];
        var eval = contract.EvaluateCoreCLR(inputs.AsSpan(), spanOut, MathBlockDomainOptions.Default);
        Assert.True(eval.IsValid);
        Assert.Equal(x.Length, eval.Rows);
        var fromParams = contract.EvaluateCoreCLR(inputs).AsVector();
        var fromList = contract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs.ToList()).AsVector();
        var fromOptions = contract.EvaluateCoreCLR(inputs.ToList(), MathBlockDomainOptions.Default).AsVector();
        for (var row = 0; row < x.Length; row++)
        {
            var bits = BitConverter.SingleToInt32Bits(expected[row]);
            Assert.Equal(bits, BitConverter.SingleToInt32Bits(fromParams[row]));
            Assert.Equal(bits, BitConverter.SingleToInt32Bits(fromList[row]));
            Assert.Equal(bits, BitConverter.SingleToInt32Bits(fromOptions[row]));
            Assert.Equal(bits, BitConverter.SingleToInt32Bits(spanOut[row]));
        }

        const int ShortRows = 4_096;
        const int LongRows = 16_384;
        var shortPair = Data(0, ShortRows, 19);
        var longPair = Data(0, LongRows, 23);
        MathBlockValue[] shortInputs = [MathBlockValue.Vector(shortPair.X), MathBlockValue.Vector(shortPair.Y), MathBlockValue.Scalar(16), MathBlockValue.Scalar(Sentinel)];
        MathBlockValue[] longInputs = [MathBlockValue.Vector(longPair.X), MathBlockValue.Vector(longPair.Y), MathBlockValue.Scalar(16), MathBlockValue.Scalar(Sentinel)];
        _ = form.Evaluate(longInputs);
        _ = form.Evaluate(shortInputs);
        var extra = Allocated(form, longInputs) - Allocated(form, shortInputs);
        var allowed = ((long)(LongRows - ShortRows) * 8L) + 2_048L;
        Assert.True(extra <= allowed, string.Create(CultureInfo.InvariantCulture, $"{extra} extra bytes; at most {allowed} allowed."));
    }

    /// <summary>
    /// Measures the largest absolute error and root mean square error against the exact source across widths and data kinds,
    /// relative to the exact statistic's spread from window to window, writing the table to the test output.
    /// </summary>
    [Theory]
    [InlineData("noise")]
    [InlineData("trend")]
    [InlineData("walk")]
    [InlineData("cauchy")]
    [InlineData("ties")]
    public void LargestErrorIsMeasuredPerKind(string kind)
    {
        const int Windows = 200;
        var worst = new List<string>();
        var within = true;
        var form = Form(Source);
        foreach (var width in new[] { 13, 24, 48, 64, 89, 256 })
        {
            var (x, y) = ErrorData(kind, Windows + width - 1, 41 + width);
            var values = form.Evaluate(
                [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]).AsVector();
            var (largest, rms, spread) = MeasureWindowErrors(x, y, values, Windows, width);
            var ratio = spread != 0.0 ? string.Create(CultureInfo.InvariantCulture, $", max/spread {largest / spread:G3}, rms/spread {rms / spread:G3}") : string.Empty;
            worst.Add(string.Create(CultureInfo.InvariantCulture, $"{kind} w={width}: largest error {largest:G3}, rms {rms:G3}, spread {spread:G3}{ratio}"));
            // Two hundred overlapping windows of width 256 span only 455 points, so sample spread collapses below the marginal std dev (~0.000866);
            // rms stays around 0.55 of the marginal std dev and 1.77 of sample spread.
            within &= string.Equals(kind, "ties", StringComparison.Ordinal)
                ? largest <= 0.5
                : rms <= 2.0 * spread && largest <= 4.0 * spread;
        }

        var lines = string.Join(Environment.NewLine, worst);
        output.WriteLine(lines);
        Assert.True(within, lines);
    }

    private static (double Largest, double Rms, double Spread) MeasureWindowErrors(
        float[] x,
        float[] y,
        MathBlockVector values,
        int windows,
        int width)
    {
        var exact = new double[windows];
        var errors = new double[windows];
        _ = Parallel.For(
            0,
            windows,
            () => (X: new float[width], Y: new float[width]),
            (start, _, buffers) =>
            {
                x.AsSpan(start, width).CopyTo(buffers.X);
                y.AsSpan(start, width).CopyTo(buffers.Y);
                var reference = MathBlockStatistics.TheilSenSlope(buffers.X, buffers.Y);
                exact[start] = reference;
                errors[start] = Math.Abs(values[start + width - 1] - reference);
                return buffers;
            },
            static _ => { });

        var largest = 0.0;
        var square = 0.0;
        for (var start = 0; start < windows; start++)
        {
            var error = errors[start];
            largest = Math.Max(largest, error);
            square += error * error;
        }

        var mean = exact.Average();
        var spread = Math.Sqrt(exact.Average(value => (value - mean) * (value - mean)));
        return (largest, Math.Sqrt(square / windows), spread);
    }

    private static (float[] X, float[] Y) ErrorData(string kind, int count, int seed)
    {
        var random = new Random(seed);
        var x = new float[count];
        var y = new float[count];
        var walk = 100.0;
        for (var row = 0; row < count; row++)
        {
            var normal = Math.Sqrt(-2 * Math.Log(1 - random.NextDouble())) * Math.Cos(2 * Math.PI * random.NextDouble());
            walk += normal;
            (x[row], y[row]) = kind switch
            {
                "noise" => (row, (float)normal),
                "trend" => (row + random.NextSingle(), (float)((0.5 * row) + (3 * normal))),
                "walk" => (row, (float)walk),
                "cauchy" => (row, (float)Math.Tan(Math.PI * (random.NextDouble() - 0.5))),
                _ => (row, random.Next(5))
            };
        }

        return (x, y);
    }

    private static long Allocated(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var smallest = long.MaxValue;
        for (var round = 0; round < 3; round++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            _ = form.Evaluate(inputs);
            smallest = Math.Min(smallest, GC.GetAllocatedBytesForCurrentThread() - before);
        }

        return smallest;
    }

    private static (MethodInfo Row, Func<long, long> ScratchValues) Core()
    {
        var core = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockTheilSen", throwOnError: true)!;
        var scratchValues = core.GetMethod("ScratchValues", BindingFlags.Static | BindingFlags.NonPublic)!;
        return (core.GetMethod("Row", BindingFlags.Static | BindingFlags.Public)!, width => (long)scratchValues.Invoke(null, [width])!);
    }

    // Pairs of series: noise, a trend, ties, all slopes equal, two different slopes, slopes that differ in the last bit,
    // extreme magnitudes, huge values, two-value jumps, and period-2 x values.
    private static (float[] X, float[] Y) Data(int kind, int count, int seed)
    {
        var random = new Random(seed);
        var x = new float[count];
        var y = new float[count];
        for (var row = 0; row < count; row++)
        {
            (x[row], y[row]) = kind switch
            {
                0 => (random.NextSingle() - 0.5f, random.NextSingle() - 0.5f),
                1 => (row + random.NextSingle(), (0.5f * row) + (3f * random.NextSingle())),
                2 => (random.Next(4), random.Next(4)),
                3 => (row, 2f * row),
                4 => (row, row < count / 2 ? row : (3f * row) - count),
                5 => (row, random.Next(2) == 0 ? row : MathF.BitIncrement(row)),
                6 => (random.Next(3) == 0 ? random.NextSingle() * 1e30f : random.NextSingle() * 1e-30f,
                    random.Next(3) == 0 ? random.NextSingle() * 1e-35f : random.NextSingle()),
                8 => (row, random.Next(2)),
                9 => (random.Next(2), random.Next(2)),
                10 => (row % 2, row % 2 != 0 ? row / 2 % 2 : 0),
                _ => (random.Next(4) switch { 0 => float.MaxValue, 1 => -float.MaxValue, _ => random.NextSingle() * 1e38f },
                    random.NextSingle() * 3e38f)
            };
        }

        return (x, y);
    }
}
