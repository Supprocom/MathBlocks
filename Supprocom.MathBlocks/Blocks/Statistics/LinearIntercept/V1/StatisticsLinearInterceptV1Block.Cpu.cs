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
