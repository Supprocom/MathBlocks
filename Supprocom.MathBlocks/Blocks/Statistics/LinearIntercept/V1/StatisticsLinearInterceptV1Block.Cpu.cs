namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.linear-intercept@1</c> mathematical operation.</summary>
    public static float LinearIntercept(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(y);
        ArgumentNullException.ThrowIfNull(x);
        MathBlockGuard.RequireCount(y.Count, x.Count, nameof(y));
        return LinearInterceptSpan(MathBlockSpans.AsSpan(x), MathBlockSpans.AsSpanSecond(y));
    }

    // The span form of LinearIntercept, shared with the window kernels: the slope and the mean of the scaled x, whose product does not depend on the
    // scale of x, taken from the mean of the scaled y; then the scale of y is taken out.
    internal static float LinearInterceptSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var yScale = MathBlockSquareScale.Of(y[..x.Length], MathBlockSquareScale.SlopeHighExponent);
        var slope = ScaledLinearSlope(x, y, xScale, yScale);
        var xMean = MathBlockSquareScale.ScaledSum(x, xScale) / x.Length;
        var yMean = MathBlockSquareScale.ScaledSum(y[..x.Length], yScale) / x.Length;
        return (yMean - slope * xMean) / yScale;
    }
}
