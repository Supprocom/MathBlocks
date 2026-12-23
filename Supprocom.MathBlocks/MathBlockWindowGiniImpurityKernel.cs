namespace Supprocom.MathBlocks;

// The kernel of window.information.gini-impurity. A window that is not a distribution by the block's own check gives NaN,
// which the base turns into the fill of an invalid row.
internal sealed class MathBlockWindowGiniImpurityKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) =>
        ProbabilityMathBlocks.IsDistributionSpan(window)
            ? 1f - MathBlockVectorMath.DotSelfSpan(window, MathBlockWindowScratch.Products(window.Length))
            : float.NaN;
}
