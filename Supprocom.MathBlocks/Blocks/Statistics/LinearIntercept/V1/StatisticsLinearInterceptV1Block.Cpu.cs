namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.linear-intercept@1</c> mathematical operation.</summary>
    public static float LinearIntercept(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(y);
        ArgumentNullException.ThrowIfNull(x);
        MathBlockGuard.RequireAtLeast(y.Count, x.Count, nameof(y));
        var xSpan = MathBlockSpans.AsSpan(x);
        var ySpan = MathBlockSpans.AsSpanSecond(y);
        return PairwiseLinearIntercept(xSpan, ySpan);
    }

    // The span form of LinearIntercept, shared with the window kernels.
    internal static float LinearInterceptSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y) => PairwiseLinearIntercept(x, y[..x.Length]);

    // Pairwise-scaled slope times the mean of x, taken from the mean of y. The mean of a longer y is that of the whole y.
    private static float PairwiseLinearIntercept(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        MathBlockSquareScale.LargestAndSums(x, y[..x.Length], out var xLargest, out var yLargest, out var xSum, out var ySum);
        var xScale = MathBlockSquareScale.Of(xLargest, MathBlockSquareScale.SlopeHighExponent);
        var xMeanScaled = (xScale == 1f ? xSum : MathBlockSquareScale.ScaledSum(x, xScale)) / x.Length;
        var xMean = MathBlockSquareScale.Mean(x, xLargest, xSum);
        var yMean = y.Length == x.Length ? MathBlockSquareScale.Mean(y, yLargest, ySum) : MathBlockSquareScale.Mean(y);
        var covariance = PairwiseCovariance(x, y, x.Length, 1, xMean, yMean, out var shift, out var xSquares);
        // A scale of 1 means the largest |x| is below 2^47 (or not finite), so xMean is the plain mean and the squares summed with the
        // covariance are those of the variance.
        var variance = xScale == 1f ? xSquares / x.Length : ScaledPopulationVariance(x, xScale);
        var scaledProduct = (covariance / variance) * xMeanScaled;
        return yMean - MathBlockSquareScale.ScaleByPowerOfTwo(scaledProduct, MathBlockSquareScale.ExponentOf(xScale) - shift);
    }
}
