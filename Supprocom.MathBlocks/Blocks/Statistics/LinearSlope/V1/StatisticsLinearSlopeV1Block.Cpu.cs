namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.linear-slope@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float LinearSlope(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(x);
        ArgumentNullException.ThrowIfNull(y);
        MathBlockGuard.RequireCount(y.Count, x.Count, nameof(y));
        // A variance of x that overflows would give a finite zero slope; the result is not finite instead.
        var variance = PopulationVariance(x);
        return Math.IsFinite(variance) ? PopulationCovariance(x, y) / variance : Math.NaN;
    }
}
