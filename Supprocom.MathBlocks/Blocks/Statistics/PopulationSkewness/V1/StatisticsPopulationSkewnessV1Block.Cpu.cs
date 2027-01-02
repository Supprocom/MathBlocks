namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-skewness@1</c> mathematical operation.</summary>
    public static float PopulationSkewness(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return PopulationSkewnessSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of PopulationSkewness, shared with the window kernels: the same accumulation in the same order.
    internal static float PopulationSkewnessSpan(ReadOnlySpan<float> span)
    {
        // The ratio does not depend on the scale, so nothing is scaled back.
        var scale = MathBlockSquareScale.Of(span);
        var mean = MathBlockSquareScale.ScaledSum(span, scale) / span.Length;
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] * scale - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= span.Length;
        third /= span.Length;
        return third / MathBlockScalar.Power(second, 1.5f);
    }
}
