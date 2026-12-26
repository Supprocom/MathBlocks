namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.linear-slope@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float LinearSlope(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(x);
        ArgumentNullException.ThrowIfNull(y);
        MathBlockGuard.RequireCount(y.Count, x.Count, nameof(y));
        return LinearSlopeSpan(MathBlockSpans.AsSpan(x), MathBlockSpans.AsSpanSecond(y));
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
