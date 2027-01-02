using System.Globalization;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.distance-correlation@2: all pairs of rows up to ExactWidth, an estimate from cut points above it,
/// a row a function of its window alone.
/// </summary>
public sealed class MathBlockWindowDistanceEstimateTests(ITestOutputHelper output)
{
    private const string Source = "statistics.distance-correlation";

    // The largest root mean square error and the largest error of the estimate that pass.
    private const double TypicalLimit = 0.07;
    private const double LargestLimit = 0.3;

    // The largest error of the all-pairs form on ordinary data.
    private const double ExactLimit = 1e-4;

    /// <summary>The kinds of data of the device and CoreCLR tests.</summary>
    internal const int Kinds = 10;

    private static readonly string[] ErrorKinds =
        ["normal", "volumes", "a third zeros", "random walk", "very uneven volumes", "one outlier each"];

    private static readonly Assembly Library = typeof(MathBlockCudaDeviceModule).Assembly;

    private static readonly int ExactWidth = (int)Library
        .GetType("Supprocom.MathBlocks.MathBlockDistanceEstimate", throwOnError: true)!
        .GetField("ExactWidth", BindingFlags.Static | BindingFlags.Public)!
        .GetRawConstantValue()!;

    /// <summary>Checks the all-pairs form against the definition over all pairs in double.</summary>
    [Fact]
    public void NarrowWindowsAreTheDefinition()
    {
        foreach (var width in new[] { 2, 3, 12, ExactWidth })
        {
            foreach (var kind in new[] { "normal", "volumes", "a third zeros", "random walk" })
            {
                var (x, y) = ErrorData(kind, width + 200, 31 + width);
                var (rows, valid) = Evaluate(x, y, width);
                for (var end = width - 1; end < x.Length; end++)
                {
                    var exact = Definition(x.AsSpan(end - width + 1, width), y.AsSpan(end - width + 1, width));
                    Assert.True(double.IsFinite(exact) == valid[end], $"w={width} {kind} row {end}");
                    if (valid[end])
                        Assert.True(Math.Abs(exact - rows[end]) <= ExactLimit, $"w={width} {kind} row {end}: {rows[end]:R} {exact:R}");
                }
            }
        }
    }

    /// <summary>Measures the errors of the estimate, writes them out and holds them.</summary>
    [Fact]
    public void TheEstimateStaysWithinItsErrors()
    {
        var failures = new List<string>();
        foreach (var width in new[] { ExactWidth + 1, 48, 89, 255, 1_024, 4_096 })
        {
            foreach (var kind in ErrorKinds)
            {
                var windows = width <= 255 ? 300 : 30;
                var errors = new double[windows];
                Parallel.For(0, windows, window =>
                {
                    var (x, y) = ErrorData(kind, width, (1_000 * width) + window);
                    var (rows, valid) = Evaluate(x, y, width);
                    var exact = Definition(x, y);
                    errors[window] = !double.IsFinite(exact) ? 0.0 : valid[^1] ? Math.Abs(exact - rows[^1]) : double.PositiveInfinity;
                });
                var typical = Math.Sqrt(errors.Average(error => error * error));
                var largest = errors.Max();
                var line = string.Create(CultureInfo.InvariantCulture, $"width {width,5} {kind,-20}: typical {typical:F4} largest {largest:F4}");
                output.WriteLine(line);
                if (!(typical <= TypicalLimit) || !(largest <= LargestLimit))
                    failures.Add(line);
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Checks that a series times a power of two has the same bits.</summary>
    [Fact]
    public void APowerOfTwoKeepsTheBits()
    {
        foreach (var width in new[] { 2, 12, ExactWidth, ExactWidth + 1, 89, 1_024 })
        {
            for (var kind = 0; kind < 4; kind++)
            {
                var (x, y) = Data(kind, width + 70, 3 + width + kind);
                var (rows, _) = Evaluate(x, y, width);
                foreach (var power in new[] { 40, -40 })
                {
                    var factor = MathF.ScaleB(1f, power);
                    var (scaled, _) = Evaluate([.. x.Select(value => value * factor)], y, width);
                    Same(rows, scaled, $"w={width} data {kind} x 2^{power}");
                    (scaled, _) = Evaluate(x, [.. y.Select(value => value * factor)], width);
                    Same(rows, scaled, $"w={width} data {kind} y 2^{power}");
                }
            }
        }
    }

    /// <summary>Checks series of both signs near the largest float and series whose range is subnormal.</summary>
    [Fact]
    public void TheEndsOfTheFloatsGiveValues()
    {
        foreach (var width in new[] { 3, 12, ExactWidth, ExactWidth + 1, 89, 1_024 })
        {
            var random = new Random(width);
            var huge = new float[width + 20];
            var tiny = new float[width + 20];
            var least = new float[width + 20];
            for (var row = 0; row < huge.Length; row++)
            {
                huge[row] = (float)(((2.0 * random.NextDouble()) - 1.0) * 3.4e38);
                tiny[row] = BitConverter.Int32BitsToSingle(random.Next(1, 1_000));
                least[row] = row % 2 == 0 ? 0f : float.Epsilon;
            }

            huge[^1] = 3.4e38f;
            huge[^2] = -3.4e38f;
            var bound = width <= ExactWidth ? ExactLimit : LargestLimit;
            foreach (var (x, y) in new[] { (huge, huge), (huge, tiny), (tiny, tiny), (least, least), (least, huge) })
            {
                var (rows, valid) = Evaluate(x, y, width);
                for (var end = width - 1; end < x.Length; end++)
                {
                    var exact = Definition(x.AsSpan(end - width + 1, width), y.AsSpan(end - width + 1, width));
                    Assert.True(double.IsFinite(exact) == valid[end], $"w={width} row {end}");
                    if (valid[end])
                        Assert.True(Math.Abs(exact - rows[end]) <= bound, $"w={width} row {end}: {rows[end]:R} {exact:R}");
                }
            }

            // Every value times 2^100 is normal, and all differences stay exact.
            var factor = MathF.ScaleB(1f, 100);
            Same(Evaluate(tiny, tiny, width).Rows, Evaluate([.. tiny.Select(value => value * factor)], tiny, width).Rows, $"w={width} subnormal");
        }
    }

    /// <summary>Checks that a row has the same bits whatever rows precede its window.</summary>
    [Fact]
    public void ARowDependsOnItsWindowAlone()
    {
        foreach (var width in new[] { 2, 12, ExactWidth + 1, 89, 4_096 })
        {
            for (var kind = 0; kind < Kinds; kind++)
            {
                var (x, y) = Data(kind, width, 71 + width + kind);
                var (beforeX, beforeY) = Data((kind + 1) % Kinds, 37, 5);
                var (alone, aloneValid) = Evaluate(x, y, width);
                var (after, afterValid) = Evaluate([.. beforeX, .. x], [.. beforeY, .. y], width);
                Assert.Equal(aloneValid[^1], afterValid[^1]);
                Assert.Equal(BitConverter.SingleToInt32Bits(alone[^1]), BitConverter.SingleToInt32Bits(after[^1]));
            }
        }
    }

    /// <summary>Checks that a constant series gives no value and that a value that is not finite is refused as before.</summary>
    [Fact]
    public void ConstantSeriesAndValuesThatAreNotFinite()
    {
        foreach (var width in new[] { 1, 2, 12, ExactWidth + 1, 4_096 })
        {
            var (x, y) = Data(0, width + 5, 9);
            var constant = Enumerable.Repeat(3f, x.Length).ToArray();
            foreach (var (left, right) in new[] { (constant, y), (x, constant) })
            {
                var (rows, valid) = Evaluate(left, right, width);
                Assert.DoesNotContain(true, valid);
                Assert.All(rows, value => Assert.Equal(-7f, value));
            }

            x[width / 2] = float.NaN;
            y[width / 2] = float.PositiveInfinity;
            Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(x));
            Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(y));
        }
    }

    /// <summary>Checks that the processor's vector form and the shared form give the same bits.</summary>
    [Fact]
    public unsafe void TheVectorFormHasTheSharedBits()
    {
        var row = Library.GetType("Supprocom.MathBlocks.MathBlockWindowDistanceCorrelationKernel", throwOnError: true)!
            .GetMethod("Row", BindingFlags.Static | BindingFlags.NonPublic)!;
        var value = Library.GetType("Supprocom.MathBlocks.MathBlockDistanceEstimate", throwOnError: true)!
            .GetMethod("Value", BindingFlags.Static | BindingFlags.Public)!;
        foreach (var width in new[] { 1, 2, 3, 4, 5, 7, 8, 9, 12, 23, 24, 25, 31, 32, 33, 63, 64, 65, 89, 255, 1_024, 4_096, 70_000 })
        {
            for (var kind = 0; kind < Kinds; kind++)
            {
                var (x, y) = Data(kind, width + (width < 256 ? 100 : 3), 17 + width + kind);
                fixed (float* px = x, py = y)
                {
                    for (var first = 0; first + width <= x.Length; first++)
                    {
                        object[] window = [Pointer.Box(px + first, typeof(float*)), Pointer.Box(py + first, typeof(float*)), width];
                        var vector = (float)row.Invoke(null, window)!;
                        var shared = (float)value.Invoke(null, window)!;
                        Assert.True(
                            float.IsNaN(vector) ? float.IsNaN(shared) : BitConverter.SingleToInt32Bits(vector) == BitConverter.SingleToInt32Bits(shared),
                            $"w={width} data {kind} row {first}: {vector:R} {shared:R}");
                    }
                }
            }
        }
    }

    /// <summary>Checks that version 1 is refused with a message that names version 2.</summary>
    [Theory]
    [InlineData("window.statistics.distance-correlation@2")]
    [InlineData("window-valid.statistics.distance-correlation@2")]
    public void VersionOneIsRefused(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var identifier = identity[..identity.IndexOf('@', StringComparison.Ordinal)];
        var refusal = Assert.Throws<KeyNotFoundException>(() => MathBlockCatalog.Standard.Get(identifier, 1));

        Assert.Contains("2", refusal.Message[refusal.Message.IndexOf("Available", StringComparison.Ordinal)..], StringComparison.Ordinal);
        Assert.Equal(identity, MathBlockCatalog.Standard.Get(identifier, 2).Identity);
    }

    /// <summary>Checks, planning only, that a wide window needs no scratch.</summary>
    [Fact]
    public void ThePlanTakesAWideWindowWithoutScratch()
    {
        const int width = 1_048_576;
        var series = MathBlockValue.Vector(new float[width + 1]);
        var contract = MathBlockCudaDeviceModule.GetOperation($"window.{Source}@2");

        var plan = contract.PlanCUDA(FormInputs([series, series], width, MathBlockValue.Scalar(0f)));

        Assert.Equal(0, plan.ScratchBytes);
    }

    /// <summary>Checks, planning only, that Spearman accepts widths past the former arithmetic cap and refuses only past its scratch limit.</summary>
    [Fact]
    public void ThePlanAcceptsWideSpearmanWindowsUpToTheScratchLimit()
    {
        const int formerArithmeticLimit = 3_024_616;
        const int scratchLimit = 67_108_832;
        var series = MathBlockValue.Vector(new float[formerArithmeticLimit + 1]);
        var contract = MathBlockCudaDeviceModule.GetOperation("window.statistics.spearman-correlation@1");

        var accepted = contract.PlanCUDA(FormInputs([series, series], formerArithmeticLimit + 1, MathBlockValue.Scalar(0f)));
        Assert.True(accepted.ScratchBytes > 0);

        var planner = Library.GetType("Supprocom.MathBlocks.Cuda.MathBlockCudaPlanner", throwOnError: true)!;
        var resolveLayout = planner
            .GetMethods(BindingFlags.Static | BindingFlags.NonPublic)
            .Single(method => string.Equals(method.Name, "ResolvePayloadLayout", StringComparison.Ordinal));
        var resolveScratch = planner
            .GetMethods(BindingFlags.Static | BindingFlags.NonPublic)
            .Single(method => string.Equals(method.Name, "ResolveScratchBytes", StringComparison.Ordinal) && method.GetParameters().Length == 5);

        int PlanScratch(int width)
        {
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var x = builder.Input("x", MathBlockType.Vector(MathBlockUnit.Dimensionless, width));
            var y = builder.Input("y", MathBlockType.Vector(MathBlockUnit.Dimensionless, width));
            var w = builder.Input("width", MathBlockType.Scalar());
            var fill = builder.Input("fill", MathBlockType.Scalar());
            var program = builder.Output("result", builder.Apply("window.statistics.spearman-correlation", 1, x, y, w, fill)).Build();
            var layout = resolveLayout.Invoke(null, [program.PlanNodes, new Dictionary<string, MathBlockValue>(StringComparer.Ordinal), MathBlockDomainOptions.Default])!;
            var node = program.PlanNodes.Single(item => item.Kind == MathBlockProgramNodeKind.Operation);
            try
            {
                return (int)resolveScratch.Invoke(null, [node, program.PlanNodes, layout, MathBlockCudaDeviceModule.DispatcherBlockSize, MathBlockDomainOptions.Default])!;
            }
            catch (TargetInvocationException exception) when (exception.InnerException is not null)
            {
                throw exception.InnerException;
            }
        }

        Assert.True(PlanScratch(scratchLimit) > 0);
        var refusal = Assert.Throws<InvalidOperationException>(() => PlanScratch(scratchLimit + 1));
        Assert.Equal(
            string.Create(
                CultureInfo.InvariantCulture,
                $"window.statistics.spearman-correlation@1: CUDA supports widths of at most {scratchLimit:N0} for this operation (scratch byte count); got {scratchLimit + 1:N0}."),
            refusal.Message);
    }

    private static void Same(float[] expected, float[] actual, string name) =>
        Assert.True(
            expected.Select(BitConverter.SingleToInt32Bits).SequenceEqual(actual.Select(BitConverter.SingleToInt32Bits)),
            name);

    private static (float[] Rows, bool[] Valid) Evaluate(float[] x, float[] y, int width)
    {
        MathBlockValue[] series = [MathBlockValue.Vector(x), MathBlockValue.Vector(y)];
        return (
            [.. Form(Source).Evaluate(FormInputs(series, width, MathBlockValue.Scalar(-7f))).AsVector()],
            [.. Validity(Source).Evaluate(ValidityInputs(series, width)).AsBooleanVector()]);
    }

    // The definition: the doubly centred distance matrices of both series, in double; NaN when a series is constant.
    private static double Definition(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var a = Centred(x);
        var b = Centred(y);
        var both = 0.0;
        var first = 0.0;
        var second = 0.0;
        for (var i = 0; i < a.Length; i++)
        {
            both += a[i] * b[i];
            first += a[i] * a[i];
            second += b[i] * b[i];
        }

        return x.IndexOfAnyExcept(x[0]) < 0 || y.IndexOfAnyExcept(y[0]) < 0
            ? double.NaN
            : Math.Sqrt(Math.Max(0.0, both) / Math.Sqrt(first * second));
    }

    private static double[] Centred(ReadOnlySpan<float> values)
    {
        var count = values.Length;
        var matrix = new double[count * count];
        var means = new double[count];
        var mean = 0.0;
        for (var i = 0; i < count; i++)
        {
            for (var j = 0; j < count; j++)
            {
                matrix[(i * count) + j] = Math.Abs((double)values[i] - values[j]);
                means[i] += matrix[(i * count) + j] / count;
            }

            mean += means[i] / count;
        }

        for (var i = 0; i < count; i++)
        {
            for (var j = 0; j < count; j++)
                matrix[(i * count) + j] += mean - means[i] - means[j];
        }

        return matrix;
    }

    // Two dependent series of one kind of the error figures.
    private static (float[] X, float[] Y) ErrorData(string kind, int count, int seed)
    {
        var random = new Random(seed);
        var x = new float[count];
        var y = new float[count];
        var walkX = 0.0;
        var walkY = 0.0;
        double Normal() => Math.Sqrt(-2 * Math.Log(1 - random.NextDouble())) * Math.Cos(2 * Math.PI * random.NextDouble());
        for (var row = 0; row < count; row++)
        {
            var u = Normal();
            var v = Normal();
            var z = (u / 2) + v;
            walkX = (0.999 * walkX) + u;
            walkY = (0.999 * walkY) + v;
            (x[row], y[row]) = kind switch
            {
                "normal" or "one outlier each" => ((float)u, (float)z),
                "volumes" => ((float)Math.Exp(1.5 * u), (float)Math.Exp(1.5 * z)),
                "very uneven volumes" => ((float)Math.Exp(3 * u), (float)Math.Exp(3 * z)),
                "a third zeros" => (random.NextDouble() < 0.33 ? 0f : (float)u, random.NextDouble() < 0.33 ? 0f : (float)z),
                "random walk" => ((float)walkX, (float)walkY),
                _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "Unknown kind of data.")
            };
        }

        if (string.Equals(kind, "one outlier each", StringComparison.Ordinal))
        {
            x[random.Next(count)] = 1_000f;
            y[random.Next(count)] = 1_000f;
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
}
