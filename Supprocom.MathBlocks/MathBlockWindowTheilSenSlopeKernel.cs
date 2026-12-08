namespace Supprocom.MathBlocks;

// The kernel of window.statistics.theil-sen-slope: pairwise slopes (y[j] - y[i]) / (x[j] - x[i]) for x[j] != x[i]
// into reused scratch, sorted with the same stable merge sort as MathBlockStatistics.TheilSenSlope.
internal sealed class MathBlockWindowTheilSenSlopeKernel : MathBlockWindowPairSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var capacity = checked((int)((long)left.Length * (left.Length - 1L) / 2L));
        if (capacity == 0)
            return float.NaN;
        var slopes = MathBlockWindowScratch.Pairs(capacity);
        var slopeCount = 0;
        for (var first = 0; first < left.Length; first++)
        {
            var xFirst = left[first];
            var yFirst = right[first];
            for (var second = first + 1; second < left.Length; second++)
            {
                var difference = left[second] - xFirst;
                if (!Math.IsFinite(difference))
                    return float.NaN;
                if (difference != 0f)
                {
                    var rise = right[second] - yFirst;
                    var slope = rise / difference;
                    if (!Math.IsFinite(rise) || !Math.IsFinite(slope))
                        return float.NaN;
                    slopes[slopeCount++] = slope;
                }
            }
        }

        if (slopeCount == 0)
            return float.NaN;
        var filled = slopes[..slopeCount];
        var work = MathBlockWindowScratch.PairWork(slopeCount)[..slopeCount];
        MathBlockCollectionPrimitives.StableMergeSort(filled, work, MathBlockCollectionPrimitives.CompareDoubleAscending);
        return MathBlockVectorMath.QuantileOfSorted(filled, 0.5f);
    }
}
