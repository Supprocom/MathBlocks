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
        var largestBits = MathBlockWindowReductionKernel.MaxMagnitudeBits(span);
        if (largestBits > MathBlockBits32.ExponentMask)
            return float.NaN;

        var scale = MathBlockScale.Of(MathBlockBits32.FromBits(largestBits));
        if (scale == 1f)
            return PopulationExcessKurtosisUnitScale(span);

        if (largestBits < MathBlockBits32.ImplicitBit)
            return PopulationExcessKurtosisAllSubnormal(span);

        var scaleBits = MathBlockBits32.ToBits(scale);
        if (scaleBits >= MathBlockWindowReductionKernel.MinFastScaleBits)
        {
            return PopulationExcessKurtosisFastScale(
                span,
                scale,
                MathBlockBits32.FromBits(scaleBits - MathBlockWindowReductionKernel.SubnormalScaleShift));
        }

        return PopulationExcessKurtosisGeneralScale(span, scale);
    }

    private static float PopulationExcessKurtosisUnitScale(ReadOnlySpan<float> span)
    {
        var mean = MathBlockVectorMath.SumSpan(span) / span.Length;
        var second = 0f;
        var fourth = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] - mean;
            var square = difference * difference;
            second += square;
            fourth += square * square;
        }

        second /= span.Length;
        fourth /= span.Length;
        return fourth / (second * second) - 3f;
    }

    private static float PopulationExcessKurtosisAllSubnormal(ReadOnlySpan<float> span)
    {
        var mean = MathBlockWindowReductionKernel.ScaledSumAllSubnormal(span) / span.Length;
        var second = 0f;
        var fourth = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = MathBlockWindowReductionKernel.ScaleSubnormalBy127(span[index]) - mean;
            var square = difference * difference;
            second += square;
            fourth += square * square;
        }

        second /= span.Length;
        fourth /= span.Length;
        return fourth / (second * second) - 3f;
    }

    private static float PopulationExcessKurtosisFastScale(ReadOnlySpan<float> span, float scale, float subScale)
    {
        var mean = MathBlockWindowReductionKernel.ScaledSumFast(span, scale, subScale) / span.Length;
        var second = 0f;
        var fourth = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = MathBlockWindowReductionKernel.ScaleByPowerOfTwoFast(span[index], scale, subScale) - mean;
            var square = difference * difference;
            second += square;
            fourth += square * square;
        }

        second /= span.Length;
        fourth /= span.Length;
        return fourth / (second * second) - 3f;
    }

    private static float PopulationExcessKurtosisGeneralScale(ReadOnlySpan<float> span, float scale)
    {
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
