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
