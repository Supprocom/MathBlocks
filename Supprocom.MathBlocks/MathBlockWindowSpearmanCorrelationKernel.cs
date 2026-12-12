namespace Supprocom.MathBlocks;

// The kernel of window.statistics.spearman-correlation: exact 1-based midranks via shared index sort and linear tie-run
// assignment (with a register-only fast path for count <= 16), followed by fused single-pass Pearson correlation over
// the rank vectors, matching MathBlockStatistics.SpearmanCorrelation bit for bit with zero allocations.
internal sealed class MathBlockWindowSpearmanCorrelationKernel : MathBlockWindowPairSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var count = left.Length;
        if (count <= 16)
            return MathBlockStatistics.SpearmanSmallFiniteSpan(left, right);

        var indices = MathBlockWindowScratch.Indices(count)[..count];
        var work = MathBlockWindowScratch.IndexWork(count)[..count];
        var leftRanks = MathBlockWindowScratch.LeftScratch(count)[..count];
        var rightRanks = MathBlockWindowScratch.RightScratch(count)[..count];

        MathBlockVectorMath.RankWithScratch(left, indices, work, leftRanks);
        MathBlockVectorMath.RankWithScratch(right, indices, work, rightRanks);
        return MathBlockStatistics.PearsonCorrelationOfRanksSpan(leftRanks, rightRanks);
    }
}
