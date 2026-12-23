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
        var yScale = MathBlockSquareScale.Of(ySpan, MathBlockSquareScale.SlopeHighExponent);
        var slope = LongerSecondCovariance(xSpan, ySpan, xScale, yScale) / ScaledPopulationVariance(xSpan, xScale);
        var xMean = MathBlockSquareScale.ScaledSum(xSpan, xScale) / xSpan.Length;
        var yMean = MathBlockSquareScale.ScaledSum(ySpan, yScale) / ySpan.Length;
        return MathBlockSquareScale.Shift(yMean - slope * xMean, -MathBlockSquareScale.ExponentOf(yScale));
    }

    // The span form of LinearIntercept, shared with the window kernels. It is computed at the scale of y: the product of
    // the slope and the mean of the scaled x does not depend on the scale of x.
    internal static float LinearInterceptSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var yScale = MathBlockSquareScale.Of(y[..x.Length], MathBlockSquareScale.SlopeHighExponent);
        var slope = ScaledLinearSlope(x, y, xScale, yScale);
        var xMean = MathBlockSquareScale.ScaledSum(x, xScale) / x.Length;
        var yMean = MathBlockSquareScale.ScaledSum(y[..x.Length], yScale) / x.Length;
        return MathBlockSquareScale.Shift(yMean - slope * xMean, -MathBlockSquareScale.ExponentOf(yScale));
    }
}
