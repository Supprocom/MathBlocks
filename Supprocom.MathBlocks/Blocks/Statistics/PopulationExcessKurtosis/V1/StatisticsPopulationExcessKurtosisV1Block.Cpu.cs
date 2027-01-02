namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-excess-kurtosis@1</c> mathematical operation.</summary>
    public static float PopulationExcessKurtosis(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return PopulationExcessKurtosisSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of PopulationExcessKurtosis, shared with the window kernels: the same accumulation in the same order.
    internal static float PopulationExcessKurtosisSpan(ReadOnlySpan<float> span)
    {
        // The ratio does not depend on the scale, so nothing is scaled back.
        var scale = MathBlockSquareScale.Of(span);
        var mean = MathBlockSquareScale.ScaledSum(span, scale) / span.Length;
        var second = 0f;
        var fourth = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] * scale - mean;
            var square = difference * difference;
            second += square;
            fourth += square * square;
        }

        second /= span.Length;
        fourth /= span.Length;
        return fourth / (second * second) - 3f;
    }
}
