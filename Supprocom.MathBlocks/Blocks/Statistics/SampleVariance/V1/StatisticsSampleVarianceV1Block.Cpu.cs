namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.sample-variance@1</c> mathematical operation.</summary>
    public static float SampleVariance(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return SampleVarianceSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of SampleVariance, shared with the window kernels.
    internal static float SampleVarianceSpan(ReadOnlySpan<float> span)
    {
        var scale = MathBlockSquareScale.Of(span);
        return SampleVarianceFromPopulation(ScaledPopulationVariance(span, scale), span.Length) / scale / scale;
    }

    // The sample variance from the population variance of count values: the same expression and order, so a count of 1
    // divides by zero.
    internal static float SampleVarianceFromPopulation(float populationVariance, int count) =>
        populationVariance * count / (count - 1f);
}
