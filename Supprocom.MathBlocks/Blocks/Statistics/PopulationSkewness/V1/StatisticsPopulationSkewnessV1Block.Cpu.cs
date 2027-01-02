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
        var largestBits = MathBlockWindowReductionKernel.MaxMagnitudeBits(span);
        if (largestBits > MathBlockBits32.ExponentMask)
            return float.NaN;

        var scale = MathBlockScale.Of(MathBlockBits32.FromBits(largestBits));
        if (scale == 1f)
            return PopulationSkewnessUnitScale(span);

        if (largestBits < MathBlockBits32.ImplicitBit)
            return PopulationSkewnessAllSubnormal(span);

        var scaleBits = MathBlockBits32.ToBits(scale);
        if (scaleBits >= MathBlockWindowReductionKernel.MinFastScaleBits)
        {
            return PopulationSkewnessFastScale(
                span,
                scale,
                MathBlockBits32.FromBits(scaleBits - MathBlockWindowReductionKernel.SubnormalScaleShift));
        }

        return PopulationSkewnessGeneralScale(span, scale);
    }

    private static float PopulationSkewnessUnitScale(ReadOnlySpan<float> span)
    {
        var mean = MathBlockVectorMath.SumSpan(span) / span.Length;
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= span.Length;
        third /= span.Length;
        return third / MathBlockScalar.Power(second, 1.5f);
    }

    private static float PopulationSkewnessAllSubnormal(ReadOnlySpan<float> span)
    {
        var mean = MathBlockWindowReductionKernel.ScaledSumAllSubnormal(span) / span.Length;
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = MathBlockWindowReductionKernel.ScaleSubnormalBy127(span[index]) - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= span.Length;
        third /= span.Length;
        return third / MathBlockScalar.Power(second, 1.5f);
    }

    private static float PopulationSkewnessFastScale(ReadOnlySpan<float> span, float scale, float subScale)
    {
        var mean = MathBlockWindowReductionKernel.ScaledSumFast(span, scale, subScale) / span.Length;
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = MathBlockWindowReductionKernel.ScaleByPowerOfTwoFast(span[index], scale, subScale) - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= span.Length;
        third /= span.Length;
        return third / MathBlockScalar.Power(second, 1.5f);
    }

    private static float PopulationSkewnessGeneralScale(ReadOnlySpan<float> span, float scale)
    {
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
