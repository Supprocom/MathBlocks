namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // The validity form of the lag: the rows for which the lag takes a value of the series.
    internal static void SequenceLagValidity(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        MathBlockFlagOutput valid)
    {
        var count = counts.Length;
        for (var row = 0; row < count; row++)
            valid.Set(row, row >= distance && counts[row] >= distance && available[row - distance]);
    }
}
