using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The kernel of window.vector.rank (LastRow lift): the average 1-based rank of window[^1] in window, computed in O(w)
// with the exact same counts (start = elements below last, end = start + elements equal to last) and arithmetic
// ((start + 1f + end) / 2f) as MathBlockVectorMath.Rank, using SIMD vector comparisons and branchless scalar tail counts
// so per-row cost is independent of input ordering and tie density.
internal sealed class MathBlockWindowRankKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window)
    {
        var count = window.Length;
        var last = window[count - 1];
        var lower = 0;
        var equal = 0;
        var index = 0;
        if (Vector256.IsHardwareAccelerated && count >= Vector256<float>.Count)
        {
            ref var start = ref MemoryMarshal.GetReference(window);
            var target = Vector256.Create(last);
            var limit = count - Vector256<float>.Count;
            for (; index <= limit; index += Vector256<float>.Count)
            {
                var current = Vector256.LoadUnsafe(ref start, (nuint)index);
                lower += BitOperations.PopCount(Vector256.ExtractMostSignificantBits(Vector256.LessThan(current, target)));
                equal += BitOperations.PopCount(Vector256.ExtractMostSignificantBits(Vector256.Equals(current, target)));
            }
        }

        for (; index < count; index++)
        {
            var current = window[index];
            var isLower = current < last;
            var isEqual = current == last;
            lower += Unsafe.As<bool, byte>(ref isLower);
            equal += Unsafe.As<bool, byte>(ref isEqual);
        }

        return lower + ((equal + 1f) / 2f);
    }
}
