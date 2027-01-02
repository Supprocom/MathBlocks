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
        var shift = Math.Min(distance, count);
        var validCount = count - shift;
        if (validCount > 0)
            ShiftValuesCore(x[shift..count], available[shift..count], counts[shift..count], distance, fill, values[..validCount]);
        if (validCount < count)
            values[validCount..count].Fill(fill);
    }
}
