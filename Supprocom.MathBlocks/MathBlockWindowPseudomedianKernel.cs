namespace Supprocom.MathBlocks;

// The kernel of window.statistics.pseudomedian: the median of the w * (w + 1) / 2 Walsh averages (v[i] + v[j]) / 2f
// over 0 <= i <= j < w, with the bits of MathBlockAdvanced.Pseudomedian on each window. The sorted averages move with
// the window (MathBlockWindowSortedPairs). An average of two finite values is never NaN but can be an infinity.
internal sealed class MathBlockWindowPseudomedianKernel : MathBlockWindowKernel
{
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var series = inputs[0].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var pairs = checked((int)((long)width * (width + 1L) / 2L));
        var lower = (pairs - 1) / 2;
        var upper = pairs / 2;
        // The validity of a row needs only the number of infinite averages on each side of the median.
        var median = !values.IsEmpty;
        var current = median ? MathBlockWindowScratch.Pairs(pairs)[..pairs] : default;
        var next = median ? MathBlockWindowScratch.PairWork(pairs)[..pairs] : default;
        var leaving = median ? MathBlockWindowScratch.LeftScratch(width)[..width] : default;
        var entering = median ? MathBlockWindowScratch.RightScratch(width)[..width] : default;
        var negative = 0;
        var positive = 0;
        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            if (start == 0)
            {
                var position = 0;
                for (var left = 0; left <= end; left++)
                {
                    for (var right = left; right <= end; right++)
                    {
                        var average = Average(series[left], series[right]);
                        negative += float.IsNegativeInfinity(average) ? 1 : 0;
                        positive += float.IsPositiveInfinity(average) ? 1 : 0;
                        if (median)
                            current[position++] = average;
                    }
                }

                if (median)
                    current.Sort();
            }
            else
            {
                for (var offset = 0; offset < width; offset++)
                {
                    var removed = Average(series[start - 1], series[start - 1 + offset]);
                    var added = Average(series[start + offset], series[end]);
                    negative += (float.IsNegativeInfinity(added) ? 1 : 0) - (float.IsNegativeInfinity(removed) ? 1 : 0);
                    positive += (float.IsPositiveInfinity(added) ? 1 : 0) - (float.IsPositiveInfinity(removed) ? 1 : 0);
                    if (median)
                    {
                        leaving[offset] = removed;
                        entering[offset] = added;
                    }
                }

                if (median)
                {
                    leaving.Sort();
                    entering.Sort();
                    MathBlockWindowSortedPairs.Replace(current, leaving, entering, next);
                    var swap = current;
                    current = next;
                    next = swap;
                }
            }

            float result;
            if (median)
                result = Median(current, series.Slice(start, width), lower, upper);
            else
                result = negative <= lower && upper < pairs - positive ? 0f : float.NaN;
            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }

    // A zero average is returned as +0f.
    private static float Average(float left, float right)
    {
        var average = (left + right) / 2f;
        return average == 0f ? 0f : average;
    }

    private static float Median(Span<float> sorted, ReadOnlySpan<float> window, int lower, int upper)
    {
        if (sorted[lower] == 0f || sorted[upper] == 0f)
        {
            var zero = MathBlockWindowSortedPairs.LowerBound(sorted, 0f);
            for (var left = 0; left < window.Length && zero <= upper; left++)
            {
                for (var right = left; right < window.Length && zero <= upper; right++)
                {
                    var average = (window[left] + window[right]) / 2f;
                    if (average != 0f)
                        continue;
                    if (zero == lower || zero == upper)
                        sorted[zero] = average;
                    zero++;
                }
            }
        }

        return MathBlockVectorMath.QuantileOfSorted(sorted, 0.5f);
    }
}
