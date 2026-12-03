namespace Supprocom.MathBlocks;

// The kernel of window.statistics.sample-standard-deviation. Width 1 divides by zero, so its rows are invalid.
internal sealed class MathBlockWindowSampleStandardDeviationKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) =>
        MathBlockStatistics.SampleStandardDeviationSpan(window);
}
