using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.distance-correlation: an approximation on whole numbers whose row is a function of its window. A row
/// slid along a series has the bits of the row built from its window alone, and it is close to the definition.
/// </summary>
public sealed class MathBlockWindowDistanceCorrelationTests
{
    private const string Source = "statistics.distance-correlation";

    /// <summary>The kinds of data of the device and CoreCLR tests.</summary>
    internal const int Kinds = 10;

    /// <summary>Checks rows slid over a series against rows built from their own window.</summary>
    [Fact]
    public void SlidRowsHaveTheBitsOfRebuiltRows()
    {
        foreach (var width in new[] { 2, 3, 12, 89, 256 })
        {
            for (var kind = 0; kind < Kinds; kind++)
            {
                var (x, y) = Data(kind, width + 300, 7 + width + kind);
                MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
                var rows = Form(Source).Evaluate(FormInputs(series, width, MathBlockValue.Scalar(-7f))).AsVector();
                var valid = Validity(Source).Evaluate(ValidityInputs(series, width)).AsBooleanVector();
                for (var end = width - 1; end < x.Length; end++)
                {
                    var start = end - width + 1;
                    var (computed, value) = WindowAlone(
                        Source, [MathBlockValue.Vector(x[start..(end + 1)]), MathBlockValue.Vector(y[start..(end + 1)])]);
                    Assert.True(computed == valid[end], $"w={width} data {kind} row {end}");
                    if (computed)
                        Assert.True(BitConverter.SingleToInt32Bits(value) == BitConverter.SingleToInt32Bits(rows[end]), $"w={width} data {kind} row {end}: {rows[end]:R} {value:R}");
                }
            }
        }
    }

    /// <summary>Checks the largest absolute error against the definition on the window's values.</summary>
    [Fact]
    public void RowsAreCloseToTheDefinition()
    {
        foreach (var width in new[] { 2, 3, 12, 89, 256, 1024 })
        {
            for (var kind = 0; kind < Kinds; kind++)
            {
                var (x, y) = Data(kind, width + (width < 256 ? 200 : 8), 31 + width + kind);
                MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
                var rows = Form(Source).Evaluate(FormInputs(series, width, MathBlockValue.Scalar(-7f))).AsVector();
                var valid = Validity(Source).Evaluate(ValidityInputs(series, width)).AsBooleanVector();
                var worst = 0.0;
                for (var end = width - 1; end < x.Length; end++)
                {
                    var exact = Exact(x.AsSpan(end - width + 1, width), y.AsSpan(end - width + 1, width));
                    Assert.True(double.IsFinite(exact) == valid[end], $"w={width} data {kind} row {end}");
                    if (valid[end])
                        worst = Math.Max(worst, Math.Abs(exact - rows[end]));
                }
                Assert.True(worst <= 2e-6, $"w={width} data {kind}: {worst:E2}");
            }
        }
    }

    /// <summary>
    /// Checks a built row and a slid row against the definition up to the widest window. The values are spread evenly over a
    /// range that takes the coarsest unit of its width: the unit's exponent is the range's, less the bits, rounded up to a
    /// multiple of 4. Each bound is just above the grid's own error on these windows, which is the definition on the values
    /// rounded to the unit against the definition on the values, both in exact whole-number arithmetic: 3.4e-7 at 16,384
    /// (unit 2^-12) and 4.0e-8 at 65,536 (unit 2^-8), and the row's last rounding to single adds at most 3e-8.
    /// </summary>
    [Theory]
    [InlineData(16_384, 3.5f, 5e-7)]
    [InlineData(65_536, 15f, 1e-7)]
    public void RowsOfWideWindowsAreWithinTheGridsError(int width, float range, double bound)
    {
        var x = new float[width + 1];
        var y = new float[width + 1];
        for (var row = 0; row < x.Length; row++)
        {
            x[row] = row * 40_503L % 65_537 / 65_537f * range;
            y[row] = x[row] + (row * 12_345L % 65_521 / 65_521f * range);
        }
        MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];

        var rows = Form(Source).Evaluate(FormInputs(series, width, MathBlockValue.Scalar(-7f))).AsVector();

        for (var end = width - 1; end < x.Length; end++)
        {
            var exact = Exact(x.AsSpan(end - width + 1, width), y.AsSpan(end - width + 1, width));
            Assert.True(Math.Abs(exact - rows[end]) <= bound, $"w={width} row {end}: {rows[end]:R} {exact:R}");
        }
    }

    /// <summary>
    /// Checks windows with one outlier in each series, which makes the steps coarse: a built row and a slid row are the
    /// definition on the values rounded to the window's steps, and a step is at most width / 2^26 of the window's range.
    /// </summary>
    [Theory]
    [InlineData(89, 9_681f)]
    [InlineData(1_024, 239_702f)]
    [InlineData(4_096, 34_947f)]
    [InlineData(16_384, 9_681f)]
    public unsafe void RowsWithOutliersAreTheDefinitionOnTheRoundedValues(int width, float outlier)
    {
        var core = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.MathBlockDistanceWindow", throwOnError: true)!;
        var quantise = core.GetMethod("Quantise", BindingFlags.Static | BindingFlags.Public)!
            .CreateDelegate<Func<float, int, long>>();
        var units = core.GetMethod("Units", BindingFlags.Static | BindingFlags.Public)!;
        var bits = (int)core.GetMethod("Bits", BindingFlags.Static | BindingFlags.Public)!.Invoke(null, [width])!;
        var random = new Random(58 + width);
        var x = new float[width + 1];
        for (var row = 0; row < x.Length; row++)
            x[row] = (float)(Math.Sqrt(-2.0 * Math.Log(1.0 - random.NextDouble())) * Math.Cos(2.0 * Math.PI * random.NextDouble()));
        var y = (float[])x.Clone();
        x[width / 3] = outlier;
        y[width / 2] = outlier;

        MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
        var rows = Form(Source).Evaluate(FormInputs(series, width, MathBlockValue.Scalar(-7f))).AsVector();
        var extremes = stackalloc float[4];
        for (var end = width - 1; end < x.Length; end++)
        {
            var windowX = x[(end - width + 1)..(end + 1)];
            var windowY = y[(end - width + 1)..(end + 1)];
            extremes[0] = windowX.Min();
            extremes[1] = windowX.Max();
            extremes[2] = windowY.Min();
            extremes[3] = windowY.Max();
            var exponentX = 0;
            var exponentY = 0;
            Assert.True((bool)units.Invoke(null, [Pointer.Box(extremes, typeof(float*)), bits, Pointer.Box(&exponentX, typeof(int*)), Pointer.Box(&exponentY, typeof(int*))])!);
            var stepX = Math.ScaleB(1.0, exponentX);
            var stepY = Math.ScaleB(1.0, exponentY);
            Assert.True(stepX <= ((double)extremes[1] - extremes[0]) * width / (1 << 26), $"w={width} row {end}: {stepX:R}");
            Assert.True(stepY <= ((double)extremes[3] - extremes[2]) * width / (1 << 26), $"w={width} row {end}: {stepY:R}");

            // A rounded value has no more significant bits than the value, so a float holds it.
            for (var index = 0; index < width; index++)
            {
                windowX[index] = (float)(quantise(windowX[index], exponentX) * stepX);
                windowY[index] = (float)(quantise(windowY[index], exponentY) * stepY);
            }

            var rounded = Exact(windowX, windowY);
            Assert.True(Math.Abs(rounded - rows[end]) <= 1e-6, $"w={width} row {end}: {rows[end]:R} {rounded:R}");
        }
    }

    /// <summary>
    /// Checks that a value that is not finite leaves nothing behind in the slid state. A vector value holds finite values
    /// only, so this calls the kernel's row, whose parts the device also runs on its input memory.
    /// </summary>
    [Fact]
    public unsafe void ARowAfterNaNAndInfinityHaveLeftIsTheRebuiltRow()
    {
        var core = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.MathBlockDistanceWindow", throwOnError: true)!;
        var row = Kernel().GetMethod("Row", BindingFlags.Static | BindingFlags.NonPublic)!;
        var bitsOf = core.GetMethod("Bits", BindingFlags.Static | BindingFlags.Public)!;
        var correlation = core.GetMethod("Correlation", BindingFlags.Static | BindingFlags.Public)!;
        const int width = 12;
        const int count = 200;
        var (x, y) = Data(0, count, 3);
        x[40] = float.NaN;
        y[90] = float.PositiveInfinity;
        x[140] = float.NegativeInfinity;
        var bits = (int)bitsOf.Invoke(null, [width])!;
        var slid = new long[10];
        var alone = new long[10];
        var slidSums = new uint[4 * width];
        var aloneSums = new uint[4 * width];
        var totals = stackalloc long[11];
        var rebuiltTotals = stackalloc long[11];
        var compared = 0;
        fixed (float* px = x, py = y)
        fixed (long* state = slid, fresh = alone)
        fixed (uint* stateSums = slidSums, freshSums = aloneSums)
        {
            for (var end = width - 1; end < count; end++)
            {
                var computed = (bool)row.Invoke(null, [Pointer.Box(px, typeof(float*)), Pointer.Box(py, typeof(float*)), end, width, bits, Pointer.Box(state, typeof(long*)), Pointer.Box(stateSums, typeof(uint*)), Pointer.Box(totals, typeof(long*))])!;
                if (Enumerable.Range(end - width + 1, width).Any(index => !float.IsFinite(x[index]) || !float.IsFinite(y[index])))
                    continue;
                alone[0] = 0L;
                var rebuiltComputed = (bool)row.Invoke(null, [Pointer.Box(px, typeof(float*)), Pointer.Box(py, typeof(float*)), end, width, bits, Pointer.Box(fresh, typeof(long*)), Pointer.Box(freshSums, typeof(uint*)), Pointer.Box(rebuiltTotals, typeof(long*))])!;
                Assert.Equal(rebuiltComputed, computed);
                if (computed)
                {
                    var value = (float)correlation.Invoke(null, [Pointer.Box(totals, typeof(long*)), width])!;
                    var rebuilt = (float)correlation.Invoke(null, [Pointer.Box(rebuiltTotals, typeof(long*)), width])!;
                    Assert.Equal(BitConverter.SingleToInt32Bits(rebuilt), BitConverter.SingleToInt32Bits(value));
                }

                compared++;
            }
        }
        Assert.True(compared > 100);
    }

    /// <summary>
    /// Checks that the last operations of a row have the bits of the hardware's when MathBlockSoftDouble does them, as on the
    /// device: the two product methods on the same totals, those of real windows and whole numbers of every size. A row that
    /// is not finite is not computed, so two values that are not finite count as equal.
    /// </summary>
    [Fact]
    public unsafe void TheWholeNumberCorrelationHasTheHardwareBits()
    {
        var assembly = typeof(MathBlockCudaDeviceModule).Assembly;
        var core = assembly.GetType("Supprocom.MathBlocks.MathBlockDistanceWindow", throwOnError: true)!;
        var kernel = assembly.GetType("Supprocom.MathBlocks.MathBlockWindowDistanceCorrelationKernel", throwOnError: true)!;
        var row = kernel.GetMethod("Row", BindingFlags.Static | BindingFlags.NonPublic)!;
        var bitsOf = core.GetMethod("Bits", BindingFlags.Static | BindingFlags.Public)!;
        var whole = core.GetMethod("Correlation", BindingFlags.Static | BindingFlags.Public)!;
        var hardware = kernel.GetMethod("Correlation", BindingFlags.Static | BindingFlags.NonPublic)!;
        var totals = new long[11];
        var held = stackalloc long[10];
        var compared = 0;
        fixed (long* state = totals)
        {
            var pointer = Pointer.Box(state, typeof(long*));
            void Check(int width, string label)
            {
                var expected = (float)hardware.Invoke(null, [pointer, width])!;
                var actual = (float)whole.Invoke(null, [pointer, width])!;
                if (float.IsFinite(expected) || float.IsFinite(actual))
                    Assert.True(BitConverter.SingleToInt32Bits(expected) == BitConverter.SingleToInt32Bits(actual), $"{label}: {actual:R} {expected:R}");
                compared++;
            }

            foreach (var width in new[] { 2, 3, 12, 89, 256 })
            {
                for (var kind = 0; kind < Kinds; kind++)
                {
                    var (x, y) = Data(kind, width + 300, 11 + width + kind);
                    var sums = new uint[4 * width];
                    var bits = (int)bitsOf.Invoke(null, [width])!;
                    held[0] = 0L;
                    fixed (float* px = x, py = y)
                    fixed (uint* rowSums = sums)
                    {
                        for (var end = width - 1; end < x.Length; end++)
                            if ((bool)row.Invoke(null, [Pointer.Box(px, typeof(float*)), Pointer.Box(py, typeof(float*)), end, width, bits, Pointer.Box(held, typeof(long*)), Pointer.Box(rowSums, typeof(uint*)), pointer])!)
                                Check(width, $"w={width} data {kind} row {end}");
                    }
                }
            }

            var random = new Random(5);
            long Whole() => random.NextInt64() >> random.Next(63);
            for (var trial = 0; trial < 100_000; trial++)
            {
                for (var index = 0; index < totals.Length; index++)
                    state[index] = Whole();
                // The low words of the 128-bit sums use all 64 bits.
                for (var index = 5; index < totals.Length; index += 2)
                    state[index] = random.NextInt64() - random.NextInt64();
                for (var index = 6; index < totals.Length; index += 2)
                    state[index] = random.Next(1 << 20);
                Check(2 + random.Next(100_000), $"trial {trial}");
            }
        }

        Assert.True(compared > 100_000);
    }

    /// <summary>
    /// Checks, planning only, the widest window and the first that is refused, where the steps get too coarse: the 32
    /// threads of a warp share a window, so a thread holds 4 * ceil(w / 32) + 26 values.
    /// </summary>
    [Fact]
    public void ThePlanTakesTheWidestWindowAndRefusesTheNext()
    {
        const int widest = 65_536;
        var series = MathBlockValue.Vector(new float[widest + 1]);
        var contract = MathBlockCudaDeviceModule.GetOperation($"window.{Source}@1");

        var plan = contract.PlanCUDA(FormInputs([series, series], widest, MathBlockValue.Scalar(0f)));
        Assert.Equal(((4 * (widest / 32)) + 26) * sizeof(float) * 128, plan.ScratchBytes);
        var refusal = Assert.ThrowsAny<Exception>(
            () => contract.PlanCUDA(FormInputs([series, series], widest + 1, MathBlockValue.Scalar(0f))));
        Assert.Contains("arithmetic", refusal.Message, StringComparison.Ordinal);
    }

    /// <summary>Checks, planning only, that the first Spearman window past its arithmetic is refused.</summary>
    [Fact]
    public void ThePlanRefusesTheFirstSpearmanWindowPastItsArithmetic()
    {
        const int widest = 3_024_616;
        var series = MathBlockValue.Vector(new float[widest + 1]);
        var contract = MathBlockCudaDeviceModule.GetOperation("window.statistics.spearman-correlation@1");

        var refusal = Assert.ThrowsAny<Exception>(
            () => contract.PlanCUDA(FormInputs([series, series], widest + 1, MathBlockValue.Scalar(0f))));
        Assert.Contains("arithmetic", refusal.Message, StringComparison.Ordinal);
    }

    /// <summary>
    /// Checks every row against a plain reference that takes P, Tx, Ty, the row sums and the 128-bit sums of their products
    /// from all pairs of each window, and then the same last step.
    /// </summary>
    [Fact]
    public unsafe void RowsHaveTheBitsOfTheSumsOverAllPairs()
    {
        var core = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.MathBlockDistanceWindow", throwOnError: true)!;
        var bitsOf = core.GetMethod("Bits", BindingFlags.Static | BindingFlags.Public)!;
        var units = core.GetMethod("Units", BindingFlags.Static | BindingFlags.Public)!;
        var quantise = core.GetMethod("Quantise", BindingFlags.Static | BindingFlags.Public)!;
        var hardware = Kernel().GetMethod("Correlation", BindingFlags.Static | BindingFlags.NonPublic)!;
        var totals = stackalloc long[11];
        var extremes = stackalloc float[4];
        foreach (var width in new[] { 1, 2, 3, 4, 5, 12, 31, 32, 33, 89 })
        {
            for (var kind = 0; kind < 5; kind++)
            {
                var (x, y) = PairData(kind, width + 200, 17 + width + kind);
                MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
                var rows = Form(Source).Evaluate(FormInputs(series, width, MathBlockValue.Scalar(-7f))).AsVector();
                var valid = Validity(Source).Evaluate(ValidityInputs(series, width)).AsBooleanVector();
                var bits = (int)bitsOf.Invoke(null, [width])!;
                for (var end = width - 1; end < x.Length; end++)
                {
                    var windowX = x[(end - width + 1)..(end + 1)];
                    var windowY = y[(end - width + 1)..(end + 1)];
                    extremes[0] = windowX.Min();
                    extremes[1] = windowX.Max();
                    extremes[2] = windowY.Min();
                    extremes[3] = windowY.Max();
                    var exponentX = 0;
                    var exponentY = 0;
                    var computed = (bool)units.Invoke(null, [Pointer.Box(extremes, typeof(float*)), bits, Pointer.Box(&exponentX, typeof(int*)), Pointer.Box(&exponentY, typeof(int*))])!;
                    var expected = -7f;
                    if (computed)
                    {
                        // A lambda cannot use a local whose address is taken.
                        var (unitX, unitY) = (exponentX, exponentY);
                        SumsOverPairs(
                            [.. windowX.Select(value => (long)quantise.Invoke(null, [value, unitX])!)],
                            [.. windowY.Select(value => (long)quantise.Invoke(null, [value, unitY])!)],
                            new Span<long>(totals, 11));
                        var value = (float)hardware.Invoke(null, [Pointer.Box(totals, typeof(long*)), width])!;
                        computed = float.IsFinite(value);
                        expected = computed ? value : expected;
                    }

                    Assert.True(computed == valid[end], $"w={width} data {kind} row {end}");
                    Assert.True(BitConverter.SingleToInt32Bits(expected) == BitConverter.SingleToInt32Bits(rows[end]), $"w={width} data {kind} row {end}: {rows[end]:R} {expected:R}");
                }
            }
        }
    }

    private static Type Kernel() => typeof(MathBlockCudaDeviceModule).Assembly.GetType(
        "Supprocom.MathBlocks.MathBlockWindowDistanceCorrelationKernel", throwOnError: true)!;

    // The totals of a window of quantised values from all pairs: P, Tx, Ty, sum a, sum b and the three sums of products.
    private static void SumsOverPairs(long[] q, long[] r, Span<long> totals)
    {
        Int128 p = 0, tx = 0, ty = 0, sumA = 0, sumB = 0;
        UInt128 products = 0, squaresA = 0, squaresB = 0;
        for (var i = 0; i < q.Length; i++)
        {
            long a = 0, b = 0;
            for (var j = 0; j < q.Length; j++)
            {
                var dx = Math.Abs(q[i] - q[j]);
                var dy = Math.Abs(r[i] - r[j]);
                a += dx;
                b += dy;
                if (j < i)
                {
                    p += (Int128)dx * dy;
                    tx += (Int128)dx * dx;
                    ty += (Int128)dy * dy;
                }
            }
            sumA += a;
            sumB += b;
            products += (UInt128)a * (UInt128)b;
            squaresA += (UInt128)a * (UInt128)a;
            squaresB += (UInt128)b * (UInt128)b;
        }
        totals[0] = (long)p;
        totals[1] = (long)tx;
        totals[2] = (long)ty;
        totals[3] = (long)sumA;
        totals[4] = (long)sumB;
        var place = 5;
        foreach (var sum in new[] { products, squaresA, squaresB })
        {
            totals[place++] = unchecked((long)(ulong)sum);
            totals[place++] = (long)(sum >> 64);
        }
    }

    // Noise, steps, a level of 1e30 with small changes, values whose unit changes every few rows, subnormals.
    private static (float[] X, float[] Y) PairData(int kind, int count, int seed)
    {
        var random = new Random(seed);
        var x = new float[count];
        var y = new float[count];
        var level = BitConverter.SingleToInt32Bits(1e30f);
        for (var row = 0; row < count; row++)
        {
            var u = (float)(random.NextDouble() - 0.5);
            var v = (float)(random.NextDouble() - 0.5);
            var scale = MathF.Pow(16f, row / 3 % 7);
            (x[row], y[row]) = kind switch
            {
                0 => (u, u + v),
                1 => (row / 7 % 5, row / 11 % 3),
                2 => (BitConverter.Int32BitsToSingle(level + random.Next(50)), BitConverter.Int32BitsToSingle(level + random.Next(3))),
                3 => (u * scale, v / scale),
                _ => (BitConverter.Int32BitsToSingle(random.Next(1, 1000)), BitConverter.Int32BitsToSingle(random.Next(1, 1000)))
            };
        }
        return (x, y);
    }

    // Normal dependent and independent, random walks, tied, mixed magnitudes, subnormal, extreme, a large level with a
    // small range, spikes, mostly constant.
    internal static (float[] X, float[] Y) Data(int kind, int count, int seed)
    {
        var random = new Random(seed);
        var x = new float[count];
        var y = new float[count];
        var walkX = 100f;
        var walkY = 100f;
        float Normal() => (float)(Math.Sqrt(-2 * Math.Log(1 - random.NextDouble())) * Math.Cos(2 * Math.PI * random.NextDouble()));
        for (var row = 0; row < count; row++)
        {
            var u = Normal();
            var v = Normal();
            (x[row], y[row]) = kind switch
            {
                0 => (u, (0.5f * u) + v),
                1 => (u, v),
                2 => (walkX += u * 0.1f, walkY += v * 0.1f),
                3 => (random.Next(4), random.Next(3)),
                4 => random.Next(5) == 0 ? (u * 1000f, v + (u * 10f)) : (u, v + (u * 0.01f)),
                5 => (BitConverter.Int32BitsToSingle(random.Next(1, 1000)), BitConverter.Int32BitsToSingle(random.Next(1, 1000))),
                6 => (u * 1e37f, v * 1e-37f),
                7 => (1e7f + random.Next(0, 8), -3e20f * (1f + (random.Next(0, 4) * 2e-7f))),
                8 => (random.Next(50) == 0 ? 1e30f : u, v),
                _ => (random.Next(20) == 0 ? u : 5f, v)
            };
        }
        return (x, y);
    }

    // The doubly centred distance moments of the definition, in double; NaN when a series is constant.
    private static double Exact(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var count = x.Length;
        var rowX = new double[count];
        var rowY = new double[count];
        var totalX = 0.0;
        var totalY = 0.0;
        for (var i = 0; i < count; i++)
        {
            for (var j = 0; j < count; j++)
            {
                rowX[i] += Math.Abs((double)x[i] - x[j]);
                rowY[i] += Math.Abs((double)y[i] - y[j]);
            }
            totalX += rowX[i];
            totalY += rowY[i];
        }
        var meanX = totalX / count / count;
        var meanY = totalY / count / count;
        var covariance = 0.0;
        var varianceX = 0.0;
        var varianceY = 0.0;
        for (var i = 0; i < count; i++)
        {
            for (var j = 0; j < count; j++)
            {
                var a = Math.Abs((double)x[i] - x[j]) - (rowX[i] / count) - (rowX[j] / count) + meanX;
                var b = Math.Abs((double)y[i] - y[j]) - (rowY[i] / count) - (rowY[j] / count) + meanY;
                covariance += a * b;
                varianceX += a * a;
                varianceY += b * b;
            }
        }
        return totalX > 0 && totalY > 0 ? Math.Sqrt(Math.Max(covariance, 0) / Math.Sqrt(varianceX * varianceY)) : double.NaN;
    }
}
