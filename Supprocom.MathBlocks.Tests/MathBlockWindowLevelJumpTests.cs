using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Series whose order statistics jump between levels far apart among the sorted values, so that a window's members lie across
/// long empty stretches of ranks: the median, the quantile, the interquartile range and the median absolute deviation, their
/// masked forms too.
/// </summary>
internal static class MathBlockWindowLevelJumpData
{
    internal const float Fill = -7f;

    internal const float Probability = 0.3333f;

    internal static readonly string[] Sources =
    [
        "vector.median", "vector.quantile", "statistics.interquartile-range", "statistics.median-absolute-deviation"
    ];

    // Two prices by turns, three by turns, and two distant levels that change every 1, 2 and 7 rows.
    internal static float[] Series(int kind, int count) =>
        [.. Enumerable.Range(0, count).Select(row => kind switch
        {
            0 => row % 2 == 0 ? 101.25f : 101.50f,
            1 => 101.25f + (0.25f * (row % 3)),
            _ => row / (kind == 2 ? 1 : kind == 3 ? 2 : 7) % 2 == 0 ? 1f + (row % 11 * 0.001f) : 1000f + (row % 13 * 0.01f)
        })];

    internal const int Kinds = 5;

    // About one slot in five is absent.
    internal static bool[] Presence(int count)
    {
        var random = new Random(count);
        return [.. Enumerable.Range(0, count).Select(_ => random.Next(5) != 0)];
    }

    internal static MathBlockValue[] Parameters(string source, float[] series) =>
        string.Equals(source, "vector.quantile", StringComparison.Ordinal)
            ? [MathBlockValue.Vector(series), MathBlockValue.Scalar(Probability)]
            : [MathBlockValue.Vector(series)];
}

/// <summary>Verifies the order statistics of series that jump between levels against sorting each window.</summary>
public sealed class MathBlockWindowLevelJumpTests
{
    /// <summary>Checks every computed row of the four sources, with every slot present and with some absent.</summary>
    /// <param name="width">The window width.</param>
    [Theory]
    [InlineData(5)]
    [InlineData(89)]
    [InlineData(1_025)]
    [InlineData(4_097)]
    public void RowsHaveTheBitsOfSortingEachWindow(int width)
    {
        var count = width + 1_500;
        for (var kind = 0; kind < MathBlockWindowLevelJumpData.Kinds; kind++)
        {
            var series = MathBlockWindowLevelJumpData.Series(kind, count);
            foreach (var masked in new[] { false, true })
            {
                var presence = masked ? MathBlockWindowLevelJumpData.Presence(count) : Enumerable.Repeat(true, count).ToArray();
                var actual = MathBlockWindowLevelJumpData.Sources.Select(source => Rows(source, series, presence, masked, width)).ToArray();
                for (var row = width - 1; row < count; row++)
                {
                    if (!presence[row])
                        continue;
                    var members = Enumerable.Range(row - width + 1, width).Where(slot => presence[slot]).Select(slot => series[slot]).ToArray();
                    Array.Sort(members);
                    var median = Quantile(members, 0.5f);
                    var distances = Array.ConvertAll(members, value => MathF.Abs(value - median));
                    Array.Sort(distances);
                    float[] expected =
                    [
                        median,
                        Quantile(members, MathBlockWindowLevelJumpData.Probability),
                        Quantile(members, 0.75f) - Quantile(members, 0.25f),
                        Quantile(distances, 0.5f)
                    ];
                    for (var source = 0; source < expected.Length; source++)
                        Assert.True(
                            BitsEqual(expected[source], actual[source][row]),
                            $"{MathBlockWindowLevelJumpData.Sources[source]} w={width} series {kind} masked {masked} row {row}: {actual[source][row]}, expected {expected[source]}");
                }
            }
        }
    }

    private static float[] Rows(string source, float[] series, bool[] presence, bool masked, int width)
    {
        var parameters = MathBlockWindowLevelJumpData.Parameters(source, series);
        var result = masked
            ? MaskedForm(source).Evaluate(MaskedInputs(source, parameters, presence, width, width - 1, MathBlockWindowLevelJumpData.Fill, true))
            : Form(source).Evaluate([.. parameters, MathBlockValue.Scalar(width), MathBlockValue.Scalar(MathBlockWindowLevelJumpData.Fill)]);
        return [.. result.AsVector()];
    }

    private static float Quantile(float[] sorted, float probability)
    {
        var position = probability * (sorted.Length - 1);
        var lower = (int)MathF.Floor(position);
        var upper = (int)MathF.Ceiling(position);
        var weight = position - lower;
        if (sorted.Length == 1)
            return sorted[0];
        return (sorted[lower] * (1.0f - weight)) + (sorted[upper] * weight);
    }
}

/// <summary>The same series on the device: the bits of CoreCLR.</summary>
[Trait("Category", "CudaDevice")]
[Trait("Category", "WindowOrderCuda")]
[Collection("CudaCard")]
public sealed class MathBlockWindowLevelJumpCudaTests
{
    /// <summary>Checks that the device gives the CoreCLR bits of the forms and the masked forms.</summary>
    /// <param name="width">The window width.</param>
    [Theory]
    [InlineData(89)]
    [InlineData(1_025)]
    public void DeviceRowsHaveTheCoreClrBits(int width)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var count = width + 20_000;
        var presence = MathBlockWindowLevelJumpData.Presence(count);
        for (var kind = 0; kind < MathBlockWindowLevelJumpData.Kinds; kind++)
        {
            var series = MathBlockWindowLevelJumpData.Series(kind, count);
            foreach (var source in MathBlockWindowLevelJumpData.Sources)
            {
                var parameters = MathBlockWindowLevelJumpData.Parameters(source, series);
                Compare(worker, Form(source),
                    [.. parameters, MathBlockValue.Scalar(width), MathBlockValue.Scalar(MathBlockWindowLevelJumpData.Fill)],
                    $"{source} w={width} series {kind}");
                Compare(worker, MaskedForm(source),
                    MaskedInputs(source, parameters, presence, width, width - 1, MathBlockWindowLevelJumpData.Fill, true),
                    $"masked {source} w={width} series {kind}");
            }
        }
    }

    private static void Compare(MathBlocksCUDAWorker worker, MathBlockOperation operation, MathBlockValue[] inputs, string name)
    {
        var expected = operation.Evaluate(inputs).AsVector().Select(BitConverter.SingleToInt32Bits);
        var named = inputs.Select((input, index) => (Name: $"input-{index}", Value: input))
            .ToDictionary(item => item.Name, item => item.Value, StringComparer.Ordinal);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        using var compiled = worker.Compile(program, named);
        var actual = compiled.Execute(named)["result"].AsVector().Select(BitConverter.SingleToInt32Bits);
        Assert.True(expected.SequenceEqual(actual), $"{name}: different rows");
    }
}
