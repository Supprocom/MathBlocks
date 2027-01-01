namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.pearson-correlation@1</c> mathematical operation. A second argument shorter than the first is an <see cref="ArgumentException"/>. A longer one is accepted; its mean is taken over all of it.</summary>
    public static float PearsonCorrelation(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireAtLeast(right.Count, left.Count, nameof(right));
        var leftSpan = MathBlockSpans.AsSpan(left);
        var rightSpan = MathBlockSpans.AsSpanSecond(right);
        return rightSpan.Length == leftSpan.Length ? PearsonCorrelationSpan(leftSpan, rightSpan) : LongerSecondCorrelation(leftSpan, rightSpan);
    }

    // A longer second argument gives the value 0.7.4 gave: its mean and its variance run over the whole argument.
    private static float LongerSecondCorrelation(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var leftScale = MathBlockSquareScale.Of(left);
        var rightScale = MathBlockSquareScale.Of(right);
        var denominator = Math.Sqrt(ScaledPopulationVariance(left, leftScale)) * Math.Sqrt(ScaledPopulationVariance(right, rightScale));
        return LongerSecondCovariance(left, right, leftScale, rightScale) / denominator;
    }

    // The span form of PearsonCorrelation, shared with the window kernels. Each side has its own scale, and the ratio does
    // not depend on either, so nothing is scaled back.
    internal static float PearsonCorrelationSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var leftScale = MathBlockSquareScale.Of(left);
        var rightScale = MathBlockSquareScale.Of(right[..left.Length]);
        var leftVariance = ScaledPopulationVariance(left, leftScale);
        var rightVariance = ScaledPopulationVariance(right[..left.Length], rightScale);
        var denominator = Math.Sqrt(leftVariance) * Math.Sqrt(rightVariance);
        return ScaledPopulationCovariance(left, right, leftScale, rightScale) / denominator;
    }
}
