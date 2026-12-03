namespace Supprocom.MathBlocks;

// The kernel of window.vector.l1-norm: L1NormSpan on each window.
internal sealed class MathBlockWindowL1NormKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) => MathBlockVectorMath.L1NormSpan(window);
}
