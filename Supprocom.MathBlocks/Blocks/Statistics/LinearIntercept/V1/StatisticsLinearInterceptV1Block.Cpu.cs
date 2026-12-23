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
        var xScale = MathBlockSquareScale.Of(xSpan, MathBlockSquareScale.SlopeHighExponent);
        var slope = LongerSecondCovariance(xSpan, ySpan, xScale, 1f) / ScaledPopulationVariance(xSpan, xScale);
        return MathBlockVectorMath.MeanSpan(ySpan) - slope * (MathBlockSquareScale.ScaledSum(xSpan, xScale) / xSpan.Length);
    }

    // The span form of LinearIntercept, shared with the window kernels: the slope and the mean of the scaled x, whose
    // product does not depend on the scale.
    internal static float LinearInterceptSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var slope = ScaledLinearSlope(x, y, xScale);
        var xMean = MathBlockSquareScale.ScaledSum(x, xScale) / x.Length;
        return MathBlockVectorMath.MeanSpan(y[..x.Length]) - slope * xMean;
    }
}
