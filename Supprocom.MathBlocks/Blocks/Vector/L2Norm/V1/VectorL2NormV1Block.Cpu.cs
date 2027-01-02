namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.l2-norm@1</c> mathematical operation.</summary>
    public static float L2Norm(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        return L2NormSpan(span, MathBlockWindowScratch.Products(span.Length));
    }

    // The span form of L2Norm, shared with the window kernels: Dot(x, x) of the values scaled by MathBlockSquareScale,
    // in the caller's scratch (at least values.Length long; the products overwrite the scaled values), and the root
    // divided by the scale.
    internal static float L2NormSpan(ReadOnlySpan<float> values, Span<float> scratch)
    {
        var largestBits = MathBlockWindowReductionKernel.MaxMagnitudeBits(values);
        if (largestBits > MathBlockBits32.ExponentMask)
            return Math.NaN;

        var scale = MathBlockScale.Of(MathBlockBits32.FromBits(largestBits));
        if (scale == 1f)
            return Math.Sqrt(DotSelfSpan(values, scratch));

        if (largestBits < MathBlockBits32.ImplicitBit)
            return MathBlockBits32.ScaleB(Math.Sqrt(SumSquaresAllSubnormal(values)), -MathBlockBits32.Bias);

        var scaleBits = MathBlockBits32.ToBits(scale);
        var power = (int)(scaleBits >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        var sumSquares = scaleBits >= MathBlockWindowReductionKernel.MinFastScaleBits
            ? SumSquaresFastScale(values, scale, MathBlockBits32.FromBits(scaleBits - MathBlockWindowReductionKernel.SubnormalScaleShift))
            : SumSquaresGeneralScale(values, scale);
        return MathBlockBits32.ScaleB(Math.Sqrt(sumSquares), -power);
    }

    internal static float SumSquaresAllSubnormal(ReadOnlySpan<float> values)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var scaled = MathBlockWindowReductionKernel.ScaleSubnormalBy127(values[index]);
            var square = scaled * scaled;
            var next = sum + square;
            correction += Math.Abs(sum) >= Math.Abs(square) ? sum - next + square : square - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    internal static float SumSquaresFastScale(ReadOnlySpan<float> values, float scale, float subScale)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var scaled = MathBlockWindowReductionKernel.ScaleByPowerOfTwoFast(values[index], scale, subScale);
            var square = scaled * scaled;
            var next = sum + square;
            correction += Math.Abs(sum) >= Math.Abs(square) ? sum - next + square : square - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    internal static float SumSquaresGeneralScale(ReadOnlySpan<float> values, float scale)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var scaled = values[index] * scale;
            var square = scaled * scaled;
            var next = sum + square;
            correction += Math.Abs(sum) >= Math.Abs(square) ? sum - next + square : square - next + sum;
            sum = next;
        }

        return sum + correction;
    }
}
