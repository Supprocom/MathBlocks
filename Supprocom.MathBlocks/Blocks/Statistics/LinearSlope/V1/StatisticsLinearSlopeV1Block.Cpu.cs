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
        var yScale = MathBlockSquareScale.Of(ySpan, MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Shift(
            LongerSecondCovariance(xSpan, ySpan, xScale, yScale) / ScaledPopulationVariance(xSpan, xScale),
            MathBlockSquareScale.ExponentOf(xScale) - MathBlockSquareScale.ExponentOf(yScale));
    }

    // The span form of LinearSlope, shared with the window kernels. Each side has its own scale: the slope of the scaled
    // values, times the x scale, over the y scale.
    internal static float LinearSlopeSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var yScale = MathBlockSquareScale.Of(y[..x.Length], MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Shift(
            ScaledLinearSlope(x, y, xScale, yScale),
            MathBlockSquareScale.ExponentOf(xScale) - MathBlockSquareScale.ExponentOf(yScale));
    }

    // The slope of y times yScale against x times xScale.
    internal static float ScaledLinearSlope(ReadOnlySpan<float> x, ReadOnlySpan<float> y, float xScale, float yScale) =>
        ScaledPopulationCovariance(x, y, xScale, yScale) / ScaledPopulationVariance(x, xScale);
}
