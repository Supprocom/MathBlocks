namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.sample-standard-deviation@1</c> mathematical operation.</summary>
    public static float SampleStandardDeviation(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return SampleStandardDeviationSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of SampleStandardDeviation, shared with the window kernels: the root of the variance of the scaled values, divided
    // by the scale.
    internal static float SampleStandardDeviationSpan(ReadOnlySpan<float> span)
    {
        var scale = MathBlockSquareScale.Of(span);
        return Math.Sqrt(SampleVarianceFromPopulation(ScaledPopulationVariance(span, scale), span.Length)) / scale;
    }
}
