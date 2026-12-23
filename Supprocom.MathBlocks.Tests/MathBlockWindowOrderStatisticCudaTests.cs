using System.Diagnostics;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The order-statistic windows (vector.median, vector.quantile, statistics.interquartile-range,
/// statistics.median-absolute-deviation, vector.rank) and the rolling median and quantile on the device: the bits of CoreCLR over several groups of rows and on every
/// kind of value, and the cost per row next to the mean's. Filter: Category=WindowOrderCuda.
/// </summary>
[Trait("Category", "CudaDevice")]
[Trait("Category", "WindowOrderCuda")]
public sealed class MathBlockWindowOrderStatisticCudaTests(ITestOutputHelper output)
{
    private static readonly string[] Sources =
    [
        "vector.median", "vector.quantile", "statistics.interquartile-range", "statistics.median-absolute-deviation", "vector.rank"
    ];

    /// <summary>Checks that the device gives the CoreCLR bits of the forms and their validity siblings.</summary>
    [Fact]
    public void DeviceRowsHaveTheCoreClrBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 2500 })
        {
            // 40,000 rows are several groups of a block at the small widths and several blocks.
            foreach (var count in new[] { width, width + 1, 40_000 })
            {
                for (var kind = 0; kind < 6; kind++)
                {
                    var series = MathBlockValue.Vector(Data(kind, count, 91 + width + kind));
                    foreach (var source in Sources)
                    {
                        foreach (var probability in string.Equals(source, "vector.quantile", StringComparison.Ordinal)
                                     ? new[] { 0f, 0.3333f, 0.9f, 1f, 1.5f }
                                     : [0.5f])
                        {
                            var inputs = Inputs(source, series, probability, width);
                            Compare(worker, Form(source), [.. inputs, MathBlockValue.Scalar(-7f)], $"{source} w={width} n={count} data {kind} p={probability}", failures);
                            Compare(worker, Validity(source), inputs, $"valid {source} w={width} n={count} data {kind} p={probability}", failures);
                        }
                    }
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Checks the cost per row of each form against ten times the mean's at the same width, in the same run.</summary>
    [Fact]
    public void DeviceRowsCostAtMostTenTimesTheMean()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        const int count = 1_000_000;
        foreach (var kind in new[] { 0, 1, 3 })
        {
            var series = MathBlockValue.Vector(Data(kind, count, 17 + kind));
            foreach (var width in new[] { 12, 89, 256 })
            {
                var mean = NanosecondsPerRow(worker, "vector.mean", series, width);
                foreach (var source in Sources)
                {
                    var cost = NanosecondsPerRow(worker, source, series, width);
                    var line = $"data {kind} w={width} {source}: {cost:F1} ns per row, {cost / mean:F2} times the mean ({mean:F1} ns)";
                    output.WriteLine(line);
                    if (cost > 10 * mean)
                        failures.Add(line);
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Checks that the device gives the CoreCLR bits of the rolling median and quantile.</summary>
    [Fact]
    public void DeviceRollingRowsHaveTheCoreClrBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        var median = MathBlockCatalog.Standard.Get("sequence.rolling-median");
        var quantile = MathBlockCatalog.Standard.Get("sequence.rolling-quantile");
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 2500 })
        {
            foreach (var count in new[] { width, width + 1, 40_000 })
            {
                for (var kind = 0; kind < 6; kind++)
                {
                    var series = MathBlockValue.Vector(Data(kind, count, 191 + width + kind));
                    Compare(worker, median, [series, MathBlockValue.Scalar(width)], $"rolling-median w={width} n={count} data {kind}", failures);
                    foreach (var probability in new[] { 0f, 0.3333f, 1f })
                        Compare(worker, quantile, [series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(probability)], $"rolling-quantile w={width} n={count} data {kind} p={probability}", failures);
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static MathBlockValue[] Inputs(string source, MathBlockValue series, float probability, int width) =>
        string.Equals(source, "vector.quantile", StringComparison.Ordinal)
            ? [series, MathBlockValue.Scalar(probability), MathBlockValue.Scalar(width)]
            : [series, MathBlockValue.Scalar(width)];

    // Ordinary, tied, mixed with signed zeros, subnormal, extreme, and a mix of the last two.
    private static float[] Data(int kind, int count, int seed)
    {
        var random = new Random(seed);
        var result = new float[count];
        for (var row = 0; row < count; row++)
        {
            result[row] = kind switch
            {
                0 => 100f + (random.NextSingle() * 10f),
                1 => random.Next(4),
                2 => random.Next(5) switch { 0 => 0f, 1 => -0f, 2 => -1f, 3 => 1f, _ => random.NextSingle() - 0.5f },
                3 => BitConverter.Int32BitsToSingle(random.Next(0, 6)) * (random.Next(2) == 0 ? 1f : -1f),
                4 => random.Next(4) switch { 0 => float.MaxValue, 1 => -float.MaxValue, 2 => float.MaxValue / 2, _ => random.NextSingle() * 1e38f },
                _ => random.Next(5) switch { 0 => 1e-45f, 1 => -0f, 2 => 1e30f, 3 => -1e30f, _ => random.NextSingle() * 1e-40f }
            };
        }

        return result;
    }

    private static MathBlocksCUDAProgram Compile(MathBlocksCUDAWorker worker, MathBlockOperation operation, Dictionary<string, MathBlockValue> named, MathBlockValue[] inputs)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        return worker.Compile(program, named);
    }

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
        inputs.Select((input, index) => new KeyValuePair<string, MathBlockValue>($"input-{index}", input))
            .ToDictionary(item => item.Key, item => item.Value, StringComparer.Ordinal);

    private static void Compare(
        MathBlocksCUDAWorker worker, MathBlockOperation operation, MathBlockValue[] inputs, string name, List<string> failures)
    {
        var expected = operation.Evaluate(inputs);
        var named = Named(inputs);
        using var compiled = Compile(worker, operation, named, inputs);
        var actual = compiled.Execute(named)["result"];
        if (expected.IsValid != actual.IsValid)
        {
            failures.Add($"{name}: valid {actual.IsValid}, expected {expected.IsValid}");
            return;
        }

        if (!expected.IsValid)
            return;
        var same = expected.Type.Kind == MathBlockValueKind.BooleanVector
            ? expected.AsBooleanVector().SequenceEqual(actual.AsBooleanVector())
            : expected.AsVector().Select(BitConverter.SingleToInt32Bits).SequenceEqual(actual.AsVector().Select(BitConverter.SingleToInt32Bits));
        if (!same)
            failures.Add($"{name}: different rows");
    }

    // The median of seven runs of a compiled program, after two warm ones.
    private static double NanosecondsPerRow(MathBlocksCUDAWorker worker, string source, MathBlockValue series, int width)
    {
        MathBlockValue[] inputs = [.. Inputs(source, series, 0.9f, width), MathBlockValue.Scalar(0f)];
        var named = Named(inputs);
        using var compiled = Compile(worker, Form(source), named, inputs);
        var samples = new double[7];
        for (var run = -2; run < samples.Length; run++)
        {
            var started = Stopwatch.GetTimestamp();
            _ = compiled.Execute(named);
            if (run >= 0)
                samples[run] = Stopwatch.GetElapsedTime(started).TotalNanoseconds / series.AsVector().Count;
        }

        Array.Sort(samples);
        return samples[samples.Length / 2];
    }
}
