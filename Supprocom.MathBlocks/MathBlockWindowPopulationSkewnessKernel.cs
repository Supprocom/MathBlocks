namespace Supprocom.MathBlocks;

// The kernel of window.statistics.population-skewness.
internal sealed class MathBlockWindowPopulationSkewnessKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) =>
        MathBlockStatistics.PopulationSkewnessSpan(window);
}
