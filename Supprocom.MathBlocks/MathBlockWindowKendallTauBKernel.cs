namespace Supprocom.MathBlocks;

// The kernel of window.statistics.kendall-tau-b: Knight (1966) O(w log w) exact concordant, discordant, left-tie and
// right-tie counts over the window slice into reused thread-static scratch, matching MathBlockStatistics.KendallTauB
// bit for bit with zero allocations.
internal sealed class MathBlockWindowKendallTauBKernel : MathBlockWindowPairSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var count = left.Length;
        if (count <= MathBlockSampleSizes.Single)
            return float.NaN;
        if (count <= 24)
            return MathBlockStatistics.KendallTauBSmallSpan(left, right);
        return MathBlockStatistics.KendallTauBSpan(
            left,
            right,
            MathBlockWindowScratch.Indices(count)[..count],
            MathBlockWindowScratch.IndexWork(count)[..count],
            MathBlockWindowScratch.LeftScratch(count)[..count],
            MathBlockWindowScratch.RightScratch(count)[..count]);
    }
}
