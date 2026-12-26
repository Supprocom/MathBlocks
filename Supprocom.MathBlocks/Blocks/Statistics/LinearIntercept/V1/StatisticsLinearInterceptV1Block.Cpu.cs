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
        if (ySpan.Length == xSpan.Length)
            return LinearInterceptSpan(xSpan, ySpan);
        // As in 0.7.4, the mean of a longer y is that of the whole y.
        return PairwiseLinearIntercept(xSpan, ySpan, MathBlockSquareScale.Mean(xSpan), MathBlockSquareScale.Mean(ySpan));
    }

    // The span form of LinearIntercept, shared with the window kernels: pairwise-scaled slope times the mean of x, taken from the mean of y.
    internal static float LinearInterceptSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var ySlice = y[..x.Length];
        return PairwiseLinearIntercept(x, ySlice, MathBlockSquareScale.Mean(x), MathBlockSquareScale.Mean(ySlice));
    }

    private static float PairwiseLinearIntercept(ReadOnlySpan<float> x, ReadOnlySpan<float> y, float xMean, float yMean)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var covariance = PairwiseCovariance(x, y, xMean, yMean, out var shift);
        var variance = ScaledPopulationVariance(x, xScale);
        var xMeanScaled = MathBlockSquareScale.ScaledSum(x, xScale) / x.Length;
        var scaledProduct = (covariance / variance) * xMeanScaled;
        return yMean - MathBlockSquareScale.ScaleByPowerOfTwo(scaledProduct, MathBlockSquareScale.ExponentOf(xScale) - shift);
    }
}
