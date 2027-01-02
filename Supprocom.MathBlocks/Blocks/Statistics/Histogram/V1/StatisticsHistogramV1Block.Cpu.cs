namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.histogram@1</c> mathematical operation.</summary>
    public static float[] Histogram(IReadOnlyList<float> values, IReadOnlyList<float> boundaries)
    {
        ArgumentNullException.ThrowIfNull(boundaries);
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[boundaries.Count + 1];
        HistogramSpan(MathBlockSpans.AsSpan(values), MathBlockSpans.AsSpanSecond(boundaries), result);
        return result;
    }

    internal static void HistogramSpan(ReadOnlySpan<float> values, ReadOnlySpan<float> boundaries, Span<float> counts)
    {
        counts.Clear();
        for (var valueIndex = 0; valueIndex < values.Length; valueIndex++)
        {
            var lower = 0;
            var upper = boundaries.Length;
            while (lower < upper)
            {
                var middle = lower + (upper - lower) / 2;
                if (values[valueIndex] <= boundaries[middle])
                    upper = middle;
                else
                    lower = middle + 1;
            }

            counts[lower]++;
        }
    }
}
