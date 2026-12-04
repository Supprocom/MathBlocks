namespace Supprocom.MathBlocks;

// The kernel of window.vector.l2-norm: the block's span form with a reused scratch buffer.
internal sealed class MathBlockWindowL2NormKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) =>
        MathBlockVectorMath.L2NormSpan(window, MathBlockWindowScratch.Products(window.Length));
}
