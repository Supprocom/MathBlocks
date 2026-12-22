namespace Supprocom.MathBlocks;

// The kernel of window.statistics.theil-sen-slope: the median of the pairwise slopes (y[j] - y[i]) / (x[j] - x[i]) for
// x[j] != x[i], with the bits of MathBlockStatistics.TheilSenSlope on each window. The sorted slopes move with the
// window (MathBlockWindowSortedPairs). A row whose window has a difference, rise or slope that is not finite, or no
// slope at all, is invalid.
internal sealed class MathBlockWindowTheilSenSlopeKernel : MathBlockWindowKernel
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
        var x = inputs[0].AsVector().Span;
        var y = inputs[1].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var capacity = checked((int)((long)width * (width - 1L) / 2L));
        // The validity of a row needs only the counts: the median of finite slopes is finite.
        var median = !values.IsEmpty;
        var current = median ? MathBlockWindowScratch.Pairs(capacity)[..capacity] : default;
        var next = median ? MathBlockWindowScratch.PairWork(capacity)[..capacity] : default;
        var leaving = median ? MathBlockWindowScratch.LeftScratch(width)[..width] : default;
        var entering = median ? MathBlockWindowScratch.RightScratch(width)[..width] : default;
        var slopes = 0;
        var overflows = 0;
        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            if (start == 0)
            {
                for (var first = 0; first < end; first++)
                {
                    for (var second = first + 1; second <= end; second++)
                    {
                        var kind = Classify(x, y, first, second, out var slope);
                        if (kind == Pair.Overflow)
                            overflows++;
                        else if (kind == Pair.Slope)
                        {
                            if (median)
                                current[slopes] = slope;
                            slopes++;
                        }
                    }
                }

                if (median)
                    current[..slopes].Sort();
            }
            else
            {
                var removed = 0;
                var added = 0;
                for (var other = start; other < end; other++)
                {
                    var kind = Classify(x, y, start - 1, other, out var slope);
                    if (kind == Pair.Overflow)
                        overflows--;
                    else if (kind == Pair.Slope)
                    {
                        if (median)
                            leaving[removed] = slope;
                        removed++;
                    }

                    kind = Classify(x, y, other, end, out slope);
                    if (kind == Pair.Overflow)
                        overflows++;
                    else if (kind == Pair.Slope)
                    {
                        if (median)
                            entering[added] = slope;
                        added++;
                    }
                }

                if (median)
                {
                    leaving[..removed].Sort();
                    entering[..added].Sort();
                    MathBlockWindowSortedPairs.Replace(current[..slopes], leaving[..removed], entering[..added], next);
                    var swap = current;
                    current = next;
                    next = swap;
                }

                slopes += added - removed;
            }

            var result = float.NaN;
            if (overflows == 0 && slopes != 0)
                result = median ? Median(current[..slopes], x.Slice(start, width), y.Slice(start, width)) : 0f;
            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }

    private enum Pair
    {
        Flat,
        Slope,
        Overflow
    }

    // The pair's part in the source's loop. A slope of zero is returned as +0f.
    private static Pair Classify(ReadOnlySpan<float> x, ReadOnlySpan<float> y, int first, int second, out float slope)
    {
        slope = 0f;
        var difference = x[second] - x[first];
        if (!Math.IsFinite(difference))
            return Pair.Overflow;
        if (difference == 0f)
            return Pair.Flat;
        var rise = y[second] - y[first];
        var quotient = rise / difference;
        if (!Math.IsFinite(rise) || !Math.IsFinite(quotient))
            return Pair.Overflow;
        if (quotient != 0f)
            slope = quotient;
        return Pair.Slope;
    }

    private static float Median(Span<float> sorted, ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var lower = (sorted.Length - 1) / 2;
        var upper = sorted.Length / 2;
        if (sorted[lower] == 0f || sorted[upper] == 0f)
        {
            var zero = MathBlockWindowSortedPairs.LowerBound(sorted, 0f);
            for (var first = 0; first < x.Length && zero <= upper; first++)
            {
                for (var second = first + 1; second < x.Length && zero <= upper; second++)
                {
                    var difference = x[second] - x[first];
                    if (difference == 0f)
                        continue;
                    var slope = (y[second] - y[first]) / difference;
                    if (slope != 0f)
                        continue;
                    if (zero == lower || zero == upper)
                        sorted[zero] = slope;
                    zero++;
                }
            }
        }

        return MathBlockVectorMath.QuantileOfSorted(sorted, 0.5f);
    }
}
