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

    // The span form of LinearSlope, shared with the window kernels: the slope of the scaled y against the scaled x, with the scales taken out.
    internal static float LinearSlopeSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var yScale = MathBlockSquareScale.Of(y[..x.Length], MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Rescale(ScaledLinearSlope(x, y, xScale, yScale), xScale, yScale);
    }

    // The slope of y times yScale against x times xScale.
    internal static float ScaledLinearSlope(ReadOnlySpan<float> x, ReadOnlySpan<float> y, float xScale, float yScale) =>
        ScaledPopulationCovariance(x, y, xScale, yScale) / ScaledPopulationVariance(x, xScale);
}
