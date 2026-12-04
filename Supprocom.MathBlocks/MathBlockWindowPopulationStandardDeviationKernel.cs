namespace Supprocom.MathBlocks;

// The kernel of window.statistics.population-standard-deviation.
internal sealed class MathBlockWindowPopulationStandardDeviationKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) =>
        MathBlockStatistics.PopulationStandardDeviationSpan(window);
}
