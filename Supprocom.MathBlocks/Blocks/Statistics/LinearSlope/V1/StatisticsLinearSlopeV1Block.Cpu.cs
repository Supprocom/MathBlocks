namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.linear-slope@1</c> mathematical operation. A second argument shorter than the first is an <see cref="ArgumentException"/>. A longer one is accepted; its mean is taken over all of it.</summary>
    public static float LinearSlope(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(x);
        ArgumentNullException.ThrowIfNull(y);
        MathBlockGuard.RequireAtLeast(y.Count, x.Count, nameof(y));
        var xSpan = MathBlockSpans.AsSpan(x);
        var ySpan = MathBlockSpans.AsSpanSecond(y);
        if (ySpan.Length == xSpan.Length)
            return LinearSlopeSpan(xSpan, ySpan);
        return PairwiseLinearSlope(xSpan, ySpan, MathBlockSquareScale.Mean(xSpan), MathBlockSquareScale.Mean(ySpan));
    }

    // The span form of LinearSlope, shared with the window kernels: pairwise-scaled covariance over variance of the scaled x, with both scales taken out.
    internal static float LinearSlopeSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var ySlice = y[..x.Length];
        return PairwiseLinearSlope(x, ySlice, MathBlockSquareScale.Mean(x), MathBlockSquareScale.Mean(ySlice));
    }

    private static float PairwiseLinearSlope(ReadOnlySpan<float> x, ReadOnlySpan<float> y, float xMean, float yMean)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var covariance = PairwiseCovariance(x, y, xMean, yMean, out var shift);
        var variance = ScaledPopulationVariance(x, xScale);
        return MathBlockSquareScale.ScaleByPowerOfTwo(covariance / variance, 2 * MathBlockSquareScale.ExponentOf(xScale) - shift);
    }
}
