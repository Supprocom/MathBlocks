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
        var xScale = MathBlockSquareScale.Of(xSpan, MathBlockSquareScale.SlopeHighExponent);
        return LongerSecondCovariance(xSpan, ySpan, xScale, 1f) / ScaledPopulationVariance(xSpan, xScale) * xScale;
    }

    // The span form of LinearSlope, shared with the window kernels. Only x, which enters squared, is scaled: the slope
    // against the scaled x, times that scale.
    internal static float LinearSlopeSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        return ScaledLinearSlope(x, y, xScale) * xScale;
    }

    // The slope of y against x times xScale.
    internal static float ScaledLinearSlope(ReadOnlySpan<float> x, ReadOnlySpan<float> y, float xScale) =>
        ScaledPopulationCovariance(x, y, xScale, 1f) / ScaledPopulationVariance(x, xScale);
}
