namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.sample-variance@1</c> mathematical operation.</summary>
    public static float SampleVariance(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return SampleVarianceFromPopulation(PopulationVariance(values), values.Count);
    }

    // The sample variance from the population variance of count values, shared with the window kernels:
    // the same expression and order, so a count of 1 divides by zero.
    internal static float SampleVarianceFromPopulation(float populationVariance, int count) =>
        populationVariance * count / (count - 1f);
}
