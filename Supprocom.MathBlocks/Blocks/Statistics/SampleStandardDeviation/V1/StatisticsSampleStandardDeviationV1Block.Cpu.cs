namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.sample-standard-deviation@1</c> mathematical operation.</summary>
    public static float SampleStandardDeviation(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return SampleStandardDeviationSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of SampleStandardDeviation, shared with the window kernels: the variance of the values scaled by
    // MathBlockSquareScale, in the thread's scratch, and the root divided by the scale.
    internal static float SampleStandardDeviationSpan(ReadOnlySpan<float> span)
    {
        var scaled = MathBlockWindowScratch.Products(span.Length)[..span.Length];
        var scale = MathBlockSquareScale.Apply(span, scaled);
        return Math.Sqrt(SampleVarianceFromPopulation(PopulationVarianceSpan(scaled), span.Length)) / scale;
    }
}
