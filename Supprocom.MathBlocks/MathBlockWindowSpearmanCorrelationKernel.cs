namespace Supprocom.MathBlocks;

// The kernel of window.statistics.spearman-correlation: average 1-based ranks of left and right via sorted binary search
// into reused scratch, followed by the exact Pearson correlation accumulation of MathBlockStatistics.PearsonCorrelation.
internal sealed class MathBlockWindowSpearmanCorrelationKernel : MathBlockWindowPairSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var count = left.Length;
        var sorted = MathBlockWindowScratch.Pairs(count)[..count];
        var work = MathBlockWindowScratch.PairWork(count)[..count];
        var leftRanks = MathBlockWindowScratch.LeftScratch(count)[..count];
        var rightRanks = MathBlockWindowScratch.RightScratch(count)[..count];

        RankSpan(left, sorted, work, leftRanks);
        RankSpan(right, sorted, work, rightRanks);

        var leftVariance = MathBlockStatistics.PopulationVarianceSpan(leftRanks);
        var rightVariance = MathBlockStatistics.PopulationVarianceSpan(rightRanks);
        if (!Math.IsFinite(leftVariance) || !Math.IsFinite(rightVariance))
            return Math.NaN;
        var denominator = Math.Sqrt(leftVariance) * Math.Sqrt(rightVariance);
        if (!Math.IsFinite(denominator))
            return Math.NaN;
        var leftMean = MathBlockVectorMath.SumSpan(leftRanks) / count;
        var rightMean = MathBlockVectorMath.SumSpan(rightRanks) / count;
        var covariance = 0f;
        for (var index = 0; index < count; index++)
            covariance += (leftRanks[index] - leftMean) * (rightRanks[index] - rightMean);
        covariance /= count;
        return covariance / denominator;
    }

    private static void RankSpan(ReadOnlySpan<float> values, Span<float> sorted, Span<float> work, Span<float> ranks)
    {
        values.CopyTo(sorted);
        MathBlockCollectionPrimitives.StableMergeSort(sorted, work, MathBlockCollectionPrimitives.CompareDoubleAscending);
        for (var index = 0; index < values.Length; index++)
        {
            var value = values[index];
            var low = 0;
            var high = sorted.Length;
            while (low < high)
            {
                var middle = low + ((high - low) / 2);
                if (sorted[middle] < value)
                    low = middle + 1;
                else
                    high = middle;
            }

            var start = low;
            high = sorted.Length;
            while (low < high)
            {
                var middle = low + ((high - low) / 2);
                if (sorted[middle] > value)
                    high = middle;
                else
                    low = middle + 1;
            }

            ranks[index] = (start + 1f + low) / 2f;
        }
    }
}
