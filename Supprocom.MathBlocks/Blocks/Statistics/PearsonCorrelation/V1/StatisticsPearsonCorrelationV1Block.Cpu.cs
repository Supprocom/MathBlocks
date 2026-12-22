namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.pearson-correlation@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float PearsonCorrelation(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireCount(right.Count, left.Count, nameof(right));
        return PearsonCorrelationSpan(MathBlockSpans.AsSpan(left), MathBlockSpans.AsSpanSecond(right));
    }

    // The span form of PearsonCorrelation, shared with the window kernels. Each side has its own scale, and the ratio does
    // not depend on either, so nothing is scaled back.
    internal static float PearsonCorrelationSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var leftScale = MathBlockSquareScale.Of(left);
        var rightScale = MathBlockSquareScale.Of(right[..left.Length]);
        var leftVariance = ScaledPopulationVariance(left, leftScale);
        var rightVariance = ScaledPopulationVariance(right[..left.Length], rightScale);
        // A moment that is not finite (from a value that is not finite) would give a finite zero; the result is then not
        // finite (invalid).
        if (!Math.IsFinite(leftVariance) || !Math.IsFinite(rightVariance))
            return Math.NaN;
        var denominator = Math.Sqrt(leftVariance) * Math.Sqrt(rightVariance);
        return Math.IsFinite(denominator)
            ? ScaledPopulationCovariance(left, right, leftScale, rightScale) / denominator
            : Math.NaN;
    }
}
