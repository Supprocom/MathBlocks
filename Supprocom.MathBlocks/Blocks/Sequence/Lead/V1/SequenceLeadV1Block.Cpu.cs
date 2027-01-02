namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // Row t of the lead is x[t + distance] when t + distance is inside the series, rows t through t + distance are chained
    // (counts[t + distance] >= distance) and x[t + distance] is available. Any other row holds the fill and is unavailable.
    // A distance equal to the series length leaves every row unavailable.
    internal static void SequenceLead(
        ReadOnlySpan<float> x,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        float fill,
        Span<float> values)
    {
        var count = x.Length;
        for (var row = 0; row < count; row++)
        {
            var found = row < count - distance && counts[row + distance] >= distance && available[row + distance];
            values[row] = found ? x[row + distance] : fill;
        }
    }
}
