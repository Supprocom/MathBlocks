namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // The validity form of the lead: the rows for which the lead takes a value of the series.
    internal static void SequenceLeadValidity(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        MathBlockFlagOutput valid)
    {
        var count = counts.Length;
        for (var row = 0; row < count; row++)
            valid.Set(row, row < count - distance && counts[row + distance] >= distance && available[row + distance]);
    }
}
