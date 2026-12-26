using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The kernel of window.information.gini-impurity. A window that is not a distribution by the block's own check gives NaN,
// which makes the row invalid. An absent row of the masked form holds 0, which leaves the check and the sum as they are.
// Checks non-negativity, the compensated probability sum, and the compensated sum of squares in one pass with no scratch write.
internal sealed class MathBlockWindowGiniImpurityKernel : MathBlockWindowPresentKernel
{
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    protected override void Rows(
        ReadOnlySpan<float> series,
        float parameter,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var filled = Present(series, present);
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        for (var end = width - 1; end < series.Length; end++)
        {
            var result = slots.Next(end) != 0 ? Evaluate(filled.Slice(end - width + 1, width)) : float.NaN;
            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }

    private static float Evaluate(ReadOnlySpan<float> window)
    {
        if (window.Length == 0)
            return float.NaN;
        var sum = 0f;
        var correction = 0f;
        var squareSum = 0f;
        var squareCorrection = 0f;
        for (var index = 0; index < window.Length; index++)
        {
            var value = window[index];
            if (!(value >= 0f))
                return float.NaN;
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;

            var square = value * value;
            var nextSquare = squareSum + square;
            squareCorrection += Math.Abs(squareSum) >= Math.Abs(square)
                ? squareSum - nextSquare + square
                : square - nextSquare + squareSum;
            squareSum = nextSquare;
        }

        return Math.Abs(sum + correction - 1f) <= MathBlockPrimitives.DistributionSumTolerance
            ? 1f - (squareSum + squareCorrection)
            : float.NaN;
    }
}
