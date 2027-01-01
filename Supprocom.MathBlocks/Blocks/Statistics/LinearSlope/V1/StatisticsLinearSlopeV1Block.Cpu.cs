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
        return PairwiseLinearSlope(xSpan, ySpan);
    }

    // The span form of LinearSlope, shared with the window kernels.
    internal static float LinearSlopeSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y) => PairwiseLinearSlope(x, y[..x.Length]);

    // Pairwise-scaled covariance over variance of the scaled x, with both scales taken out. The mean of a longer y is that of the whole y.
    private static float PairwiseLinearSlope(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        MathBlockSquareScale.LargestAndSums(x, y[..x.Length], out var xLargest, out var yLargest, out var xSum, out var ySum);
        var xScale = MathBlockSquareScale.Of(xLargest, MathBlockSquareScale.SlopeHighExponent);
        var xMean = MathBlockSquareScale.Mean(x, xLargest, xSum);
        var yMean = y.Length == x.Length ? MathBlockSquareScale.Mean(y, yLargest, ySum) : MathBlockSquareScale.Mean(y);
        var covariance = PairwiseCovariance(x, y, x.Length, 1, xMean, yMean, out var shift, out var xSquares);
        // A scale of 1 means the largest |x| is below 2^47 (or not finite), so xMean is the plain mean and the squares summed with the
        // covariance are those of the variance.
        var variance = xScale == 1f ? xSquares / x.Length : ScaledPopulationVariance(x, xScale);
        return MathBlockSquareScale.ScaleByPowerOfTwo(covariance / variance, 2 * MathBlockSquareScale.ExponentOf(xScale) - shift);
    }
}
