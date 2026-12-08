namespace Supprocom.MathBlocks;

// The kernel of window.statistics.kendall-tau-b: exact pairwise concordant, discordant, left-tie and right-tie counts
// over the window slice, matching MathBlockStatistics.KendallTauB bit for bit with zero allocations.
internal sealed class MathBlockWindowKendallTauBKernel : MathBlockWindowPairSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        long concordant = 0;
        long discordant = 0;
        long leftTies = 0;
        long rightTies = 0;
        for (var first = 0; first < left.Length; first++)
        {
            for (var second = first + 1; second < left.Length; second++)
            {
                var leftSign = Math.Sign(left[first] - left[second]);
                var rightSign = Math.Sign(right[first] - right[second]);
                if (leftSign == 0 && rightSign == 0)
                    continue;
                if (leftSign == 0)
                    leftTies++;
                else if (rightSign == 0)
                    rightTies++;
                else if (leftSign == rightSign)
                    concordant++;
                else
                    discordant++;
            }
        }

        return (concordant - discordant) / Math.Sqrt((float)(concordant + discordant + leftTies) * (concordant + discordant + rightTies));
    }
}
