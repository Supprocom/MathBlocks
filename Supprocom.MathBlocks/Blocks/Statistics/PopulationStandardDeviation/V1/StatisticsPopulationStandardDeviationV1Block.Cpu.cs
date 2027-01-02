namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-standard-deviation@1</c> mathematical operation.</summary>
    public static float PopulationStandardDeviation(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return PopulationStandardDeviationSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of PopulationStandardDeviation, shared with the window kernels: the root of the variance of the scaled values, divided
    // by the scale.
    internal static float PopulationStandardDeviationSpan(ReadOnlySpan<float> span)
    {
        var scale = MathBlockSquareScale.Of(span);
        return Math.Sqrt(ScaledPopulationVariance(span, scale)) / scale;
    }
}
