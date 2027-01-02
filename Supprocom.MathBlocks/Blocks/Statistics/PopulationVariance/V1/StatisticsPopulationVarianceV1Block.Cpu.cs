namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-variance@1</c> mathematical operation.</summary>
    public static float PopulationVariance(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return PopulationVarianceSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of PopulationVariance, shared with the window kernels. The variance of the scaled values is divided by
    // the scale twice: the sum of squares can leave the range although the mean of the squares does not.
    internal static float PopulationVarianceSpan(ReadOnlySpan<float> span)
    {
        var scale = MathBlockSquareScale.Of(span);
        return ScaledPopulationVariance(span, scale) / scale / scale;
    }

    // The population variance of the values times scale, shared by the variances and the standard deviations.
    internal static unsafe float ScaledPopulationVariance(ReadOnlySpan<float> span, float scale)
    {
        fixed (float* first = span)
            return MathBlockScale.ScaledVariance(first, span.Length, scale);
    }
}
