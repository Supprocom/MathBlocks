namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.root-mean-square@1</c> mathematical operation.</summary>
    public static float RootMeanSquare(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        return RootMeanSquareSpan(span, MathBlockWindowScratch.Products(span.Length));
    }

    // The span form of RootMeanSquare, shared with the window kernels: Dot(x, x) of the values scaled by
    // MathBlockSquareScale, in the caller's scratch (at least values.Length long; the products overwrite the scaled
    // values), divided by the count, and the root divided by the scale.
    internal static float RootMeanSquareSpan(ReadOnlySpan<float> values, Span<float> scratch)
    {
        var largestBits = MathBlockWindowReductionKernel.MaxMagnitudeBits(values);
        if (largestBits > MathBlockBits32.ExponentMask)
            return Math.NaN;

        var scale = MathBlockScale.Of(MathBlockBits32.FromBits(largestBits));
        if (scale == 1f)
            return Math.Sqrt(MathBlockVectorMath.DotSelfSpan(values, scratch) / values.Length);

        if (largestBits < MathBlockBits32.ImplicitBit)
            return MathBlockBits32.ScaleB(Math.Sqrt(MathBlockVectorMath.SumSquaresAllSubnormal(values) / values.Length), -MathBlockBits32.Bias);

        var scaleBits = MathBlockBits32.ToBits(scale);
        var power = (int)(scaleBits >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        var sumSquares = scaleBits >= MathBlockWindowReductionKernel.MinFastScaleBits
            ? MathBlockVectorMath.SumSquaresFastScale(values, scale, MathBlockBits32.FromBits(scaleBits - MathBlockWindowReductionKernel.SubnormalScaleShift))
            : MathBlockVectorMath.SumSquaresGeneralScale(values, scale);
        return MathBlockBits32.ScaleB(Math.Sqrt(sumSquares / values.Length), -power);
    }
}
