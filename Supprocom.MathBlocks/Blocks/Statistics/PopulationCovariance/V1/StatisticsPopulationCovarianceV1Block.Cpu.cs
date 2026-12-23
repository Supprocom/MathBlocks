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

    // The covariance of the values times their scales, with the scales taken out: the scales are 1 below 2^47 and from 2^-7 up, and without them the
    // products of the deviations of very large or very small values leave the range.
    internal static float PopulationCovarianceSpan(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan)
    {
        var leftScale = MathBlockSquareScale.Of(leftSpan, MathBlockSquareScale.SlopeHighExponent);
        var rightScale = MathBlockSquareScale.Of(rightSpan[..leftSpan.Length], MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Divide(ScaledPopulationCovariance(leftSpan, rightSpan, leftScale, rightScale), leftScale, rightScale);
    }

    // The population covariance of the left values times leftScale and the right values times rightScale. The covariance
    // itself takes both as 1: a value that enters linearly is not scaled.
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
