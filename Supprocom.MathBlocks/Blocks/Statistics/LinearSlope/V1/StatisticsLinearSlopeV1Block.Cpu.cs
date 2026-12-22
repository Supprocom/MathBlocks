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

    // The span form of LinearSlope, shared with the window kernels: the slope of the scaled values, moved by the difference
    // of the two exponents in one rounding.
    internal static float LinearSlopeSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var xPower = MathBlockSquareScale.Power(x);
        var yPower = MathBlockSquareScale.Power(y[..x.Length]);
        var slope = ScaledLinearSlope(x, y, MathBlockSquareScale.OfPower(xPower), MathBlockSquareScale.OfPower(yPower));
        return Math.ScaleB(slope, xPower - yPower);
    }

    // The slope of the values times their scales. A variance that is not finite (from a value that is not finite) would give
    // a finite zero slope; the result is not finite instead.
    internal static float ScaledLinearSlope(ReadOnlySpan<float> x, ReadOnlySpan<float> y, float xScale, float yScale)
    {
        var variance = ScaledPopulationVariance(x, xScale);
        return Math.IsFinite(variance) ? ScaledPopulationCovariance(x, y, xScale, yScale) / variance : Math.NaN;
    }
}
