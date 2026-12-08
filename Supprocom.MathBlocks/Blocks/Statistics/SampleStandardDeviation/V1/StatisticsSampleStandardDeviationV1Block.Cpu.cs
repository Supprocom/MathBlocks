namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.sample-standard-deviation@1</c> mathematical operation.</summary>
    public static float SampleStandardDeviation(IReadOnlyList<float> values) => Math.Sqrt(SampleVariance(values));

    // The span form of SampleStandardDeviation, shared with the window kernels.
    internal static float SampleStandardDeviationSpan(ReadOnlySpan<float> span) =>
        Math.Sqrt(SampleVarianceFromPopulation(PopulationVarianceSpan(span), span.Length));
}
