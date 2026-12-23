using System.Diagnostics;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.pseudomedian on the device: the bits of CoreCLR on every kind of value, and the cost per row next to
/// the mean's. Filter: Category=WindowPseudomedianCuda.
/// </summary>
[Trait("Category", "CudaDevice")]
[Trait("Category", "WindowPseudomedianCuda")]
public sealed class MathBlockWindowPseudomedianCudaTests(ITestOutputHelper output)
{
    private const string Source = "statistics.pseudomedian";

    /// <summary>Checks that the device gives the CoreCLR bits of the form and its validity sibling.</summary>
    [Fact]
    public void DeviceRowsHaveTheCoreClrBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 2500 })
        {
            foreach (var count in new[] { width, width + 1, 40_000 })
            {
                for (var kind = 0; kind < 6; kind++)
                {
                    MathBlockValue[] inputs = [MathBlockValue.Vector(Data(kind, count, 91 + width + kind)), MathBlockValue.Scalar(width)];
                    Compare(worker, Form(Source), [.. inputs, MathBlockValue.Scalar(-7f)], $"w={width} n={count} data {kind}", failures);
                    Compare(worker, Validity(Source), inputs, $"valid w={width} n={count} data {kind}", failures);
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Checks the cost per row against ten times the mean's at the same width, in the same run.</summary>
    [Fact]
    public void DeviceRowsCostAtMostTenTimesTheMean()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        foreach (var kind in new[] { 0, 1, 3 })
        {
            var series = MathBlockValue.Vector(Data(kind, 1_000_000, 17 + kind));
            foreach (var width in new[] { 12, 89, 256 })
            {
                var mean = NanosecondsPerRow(worker, "vector.mean", series, width);
                var cost = NanosecondsPerRow(worker, Source, series, width);
                var line = $"data {kind} w={width}: {cost:F1} ns per row, {cost / mean:F2} times the mean ({mean:F1} ns)";
                output.WriteLine(line);
                if (cost > 10 * mean)
                    failures.Add(line);
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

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
        var builder = new MathBlockProgramBuilder(Windowed);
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
        MathBlockValue[] inputs = [series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];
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
