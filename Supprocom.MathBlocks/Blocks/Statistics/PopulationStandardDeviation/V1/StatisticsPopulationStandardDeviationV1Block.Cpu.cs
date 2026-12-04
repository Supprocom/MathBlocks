namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-standard-deviation@1</c> mathematical operation.</summary>
    public static float PopulationStandardDeviation(IReadOnlyList<float> values) => Math.Sqrt(PopulationVariance(values));

    // The span form of PopulationStandardDeviation, shared with the window kernels.
    internal static float PopulationStandardDeviationSpan(ReadOnlySpan<float> span) => Math.Sqrt(PopulationVarianceSpan(span));
}
