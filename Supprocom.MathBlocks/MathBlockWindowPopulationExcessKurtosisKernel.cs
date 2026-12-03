namespace Supprocom.MathBlocks;

// The kernel of window.statistics.population-excess-kurtosis.
internal sealed class MathBlockWindowPopulationExcessKurtosisKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window) =>
        MathBlockStatistics.PopulationExcessKurtosisSpan(window);
}
