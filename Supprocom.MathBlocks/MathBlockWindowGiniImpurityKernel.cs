namespace Supprocom.MathBlocks;

// The kernel of window.information.gini-impurity. A window that is not a distribution by the block's own check gives NaN,
// which makes the row invalid. An absent row of the masked form holds 0, which leaves the check and the sum as they are.
internal sealed class MathBlockWindowGiniImpurityKernel : MathBlockWindowPresentKernel
{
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
            var window = filled.Slice(end - width + 1, width);
            var result = slots.Next(end) != 0 && ProbabilityMathBlocks.IsDistributionSpan(window)
                ? 1f - MathBlockVectorMath.DotSelfSpan(window, MathBlockWindowScratch.Products(window.Length))
                : float.NaN;
            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }
}
