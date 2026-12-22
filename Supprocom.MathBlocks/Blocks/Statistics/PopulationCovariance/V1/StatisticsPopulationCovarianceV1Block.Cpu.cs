namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-covariance@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float PopulationCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireCount(right.Count, left.Count, nameof(right));
        var leftSpan = MathBlockSpans.AsSpan(left);
        var rightSpan = MathBlockSpans.AsSpanSecond(right);
        return PopulationCovarianceSpan(leftSpan, rightSpan);
    }

    // Each side has its own scale, and both are taken out of the covariance of the scaled values in one rounding.
    internal static float PopulationCovarianceSpan(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan)
    {
        var leftPower = MathBlockSquareScale.Power(leftSpan);
        var rightPower = MathBlockSquareScale.Power(rightSpan[..leftSpan.Length]);
        var scaled = ScaledPopulationCovariance(
            leftSpan, rightSpan, MathBlockSquareScale.OfPower(leftPower), MathBlockSquareScale.OfPower(rightPower));
        return Math.ScaleB(scaled, -(leftPower + rightPower));
    }

    // The population covariance of the left values times leftScale and the right values times rightScale.
    internal static float ScaledPopulationCovariance(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan, float leftScale, float rightScale)
    {
        var leftMean = MathBlockSquareScale.ScaledSum(leftSpan, leftScale) / leftSpan.Length;
        var rightMean = MathBlockSquareScale.ScaledSum(rightSpan[..leftSpan.Length], rightScale) / leftSpan.Length;
        var sum = 0f;
        for (var index = 0; index < leftSpan.Length; index++)
            sum += (leftSpan[index] * leftScale - leftMean) * (rightSpan[index] * rightScale - rightMean);
        return sum / leftSpan.Length;
    }
}
