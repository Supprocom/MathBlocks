using System.Diagnostics;
using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.theil-sen-slope on the device: the bits of CoreCLR on every kind of value, and the cost per row next to
/// the mean's. Filter: Category=WindowTheilSenCuda.
/// </summary>
[Collection("CudaCard")]
[Trait("Category", "CudaDevice")]
[Trait("Category", "WindowTheilSenCuda")]
public sealed class MathBlockWindowTheilSenCudaTests(ITestOutputHelper output)
{
    private const string Source = "statistics.theil-sen-slope";

    /// <summary>Checks that the device gives the CoreCLR bits of the form and its validity sibling.</summary>
    [Fact]
    public void DeviceRowsHaveTheCoreClrBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var form = Form(Source);
        var validity = Validity(Source);
        var failures = new List<string>();
        foreach (var width in new[] { 1, 2, 3, 9, 10, 12, 89, 256 })
        {
            foreach (var count in new[] { width, width + 1, 20_000 })
            {
                for (var kind = 0; kind < 8; kind++)
                {
                    var (x, y) = Data(kind, count, 91 + width + kind);
                    MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width)];
                    Compare(worker, form, [.. inputs, MathBlockValue.Scalar(-7f)], $"w={width} n={count} data {kind}", failures);
                    Compare(worker, validity, inputs, $"valid w={width} n={count} data {kind}", failures);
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
        foreach (var kind in new[] { 0, 1, 2 })
        {
            var (x, y) = Data(kind, 1_000_000, 17 + kind);
            foreach (var width in new[] { 12, 89, 256 })
            {
                var mean = NanosecondsPerRow(
                    worker, "vector.mean", [MathBlockValue.Vector(x), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]);
                var cost = NanosecondsPerRow(
                    worker, Source, [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]);
                var line = string.Create(CultureInfo.InvariantCulture, $"data {kind} w={width}: {cost:F1} ns per row, {cost / mean:F2} times the mean ({mean:F1} ns)");
                output.WriteLine(line);
                if (cost > 10 * mean)
                    failures.Add(line);
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // Pairs of series: noise, a trend, ties, all slopes equal, two different slopes, slopes that differ in the last bit,
    // extreme magnitudes, and huge values.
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
                _ => (random.Next(4) switch { 0 => float.MaxValue, 1 => -float.MaxValue, _ => random.NextSingle() * 1e38f },
                    random.NextSingle() * 3e38f)
            };
        }

        return (x, y);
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
        var named = Named(inputs);
        MathBlockValue expected = default;
        MathBlockValue actual = default;
        Parallel.Invoke(
            () => expected = operation.Evaluate(inputs),
            () =>
            {
                using var compiled = Compile(worker, operation, named, inputs);
                actual = compiled.Execute(named)["result"];
            });
        if (expected.IsValid != actual.IsValid)
        {
            failures.Add($"{name}: valid {actual.IsValid}, expected {expected.IsValid}");
            return;
        }

        if (!expected.IsValid)
            return;
        var same = expected.Type.Kind == MathBlockValueKind.BooleanVector
            ? SameFlags(expected.AsBooleanVector(), actual.AsBooleanVector())
            : SameBits(expected.AsVector(), actual.AsVector());
        if (!same)
            failures.Add($"{name}: different rows");
    }

    private static bool SameFlags(MathBlockBooleanVector expected, MathBlockBooleanVector actual)
    {
        if (expected.Count != actual.Count)
            return false;
        for (var row = 0; row < expected.Count; row++)
        {
            if (expected[row] != actual[row])
                return false;
        }

        return true;
    }

    private static bool SameBits(MathBlockVector expected, MathBlockVector actual)
    {
        if (expected.Count != actual.Count)
            return false;
        for (var row = 0; row < expected.Count; row++)
        {
            if (BitConverter.SingleToInt32Bits(expected[row]) != BitConverter.SingleToInt32Bits(actual[row]))
                return false;
        }

        return true;
    }

    // The median of seven runs of a compiled program, after two warm ones.
    private static double NanosecondsPerRow(MathBlocksCUDAWorker worker, string source, MathBlockValue[] inputs)
    {
        var named = Named(inputs);
        using var compiled = Compile(worker, Form(source), named, inputs);
        var samples = new double[7];
        for (var run = -2; run < samples.Length; run++)
        {
            var started = Stopwatch.GetTimestamp();
            _ = compiled.Execute(named);
            if (run >= 0)
                samples[run] = Stopwatch.GetElapsedTime(started).TotalNanoseconds / inputs[0].AsVector().Count;
        }

        Array.Sort(samples);
        return samples[samples.Length / 2];
    }
}
