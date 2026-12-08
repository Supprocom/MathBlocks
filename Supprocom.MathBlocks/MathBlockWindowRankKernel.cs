namespace Supprocom.MathBlocks;

// The kernel of window.vector.rank (LastRow lift): the average 1-based rank of window[^1] in window, computed in O(w)
// with the exact same counts (start = elements below last, end = start + elements equal to last) and arithmetic
// ((start + 1f + end) / 2f) as MathBlockVectorMath.Rank.
internal sealed class MathBlockWindowRankKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window)
    {
        var last = window[^1];
        var lower = 0;
        var equal = 0;
        for (var index = 0; index < window.Length; index++)
        {
            var current = window[index];
            if (current < last)
                lower++;
            else if (current == last)
                equal++;
        }

        var end = lower + equal;
        return (lower + 1f + end) / 2f;
    }
}
