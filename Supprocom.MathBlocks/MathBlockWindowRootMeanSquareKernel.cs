namespace Supprocom.MathBlocks;

// The kernel of window.statistics.root-mean-square: the block's span form with a reused scratch buffer.
internal sealed class MathBlockWindowRootMeanSquareKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) =>
        MathBlockStatistics.RootMeanSquareSpan(window, MathBlockWindowScratch.Products(window.Length));
}
