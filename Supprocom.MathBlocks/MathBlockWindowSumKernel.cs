namespace Supprocom.MathBlocks;

// The kernel of window.vector.sum: SumSpan on each window.
internal sealed class MathBlockWindowSumKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) => MathBlockVectorMath.SumSpan(window);
}
