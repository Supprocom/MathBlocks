namespace Supprocom.MathBlocks;

// The sorted values of all pairs of a sliding window, for the window forms that take the median of them. When the window
// moves one row, only the pairs of the leaving row go and only the pairs of the entering row come, so the sorted values
// are updated by one merge instead of being sorted again. Every zero is stored as +0f: the source's stable sort keeps
// -0f and +0f in pair order, so the sign of a zero at a median position is read back from the pairs in that order.
internal static class MathBlockWindowSortedPairs
{
    // Writes sorted without the values of removed and with the values of added into output. All three inputs are
    // ascending and free of NaN, and every value of removed occurs in sorted as often as in removed.
    internal static void Replace(
        ReadOnlySpan<float> sorted,
        ReadOnlySpan<float> removed,
        ReadOnlySpan<float> added,
        Span<float> output)
    {
        var source = 0;
        var target = 0;
        var removal = 0;
        var addition = 0;
        while (removal < removed.Length || addition < added.Length)
        {
            var remove = addition == added.Length ||
                (removal < removed.Length && removed[removal] <= added[addition]);
            var position = source + LowerBound(sorted[source..], remove ? removed[removal] : added[addition]);
            sorted[source..position].CopyTo(output[target..]);
            target += position - source;
            source = position;
            if (remove)
            {
                source++;
                removal++;
            }
            else
            {
                output[target++] = added[addition++];
            }
        }

        sorted[source..].CopyTo(output[target..]);
    }

    // The number of values of the ascending span that are less than value.
    internal static int LowerBound(ReadOnlySpan<float> sorted, float value)
    {
        var low = 0;
        var high = sorted.Length;
        while (low < high)
        {
            var middle = (low + high) >>> 1;
            if (sorted[middle] < value)
                low = middle + 1;
            else
                high = middle;
        }

        return low;
    }
}
