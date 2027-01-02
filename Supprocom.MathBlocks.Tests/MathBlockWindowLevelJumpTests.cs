using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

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
