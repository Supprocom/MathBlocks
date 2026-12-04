namespace Supprocom.MathBlocks;

// The kernel of window.vector.mean: MeanSpan (SumSpan divided by the length) on each window.
internal sealed class MathBlockWindowMeanKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) => MathBlockVectorMath.MeanSpan(window);
}
