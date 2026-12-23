namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-covariance@1</c> mathematical operation. A second argument shorter than the first is an <see cref="ArgumentException"/>. A longer one is accepted; its mean is taken over all of it.</summary>
    public static float PopulationCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireAtLeast(right.Count, left.Count, nameof(right));
        var leftSpan = MathBlockSpans.AsSpan(left);
        var rightSpan = MathBlockSpans.AsSpanSecond(right);
        if (rightSpan.Length == leftSpan.Length)
            return PopulationCovarianceSpan(leftSpan, rightSpan);
        var leftScale = MathBlockSquareScale.Of(leftSpan, MathBlockSquareScale.SlopeHighExponent);
        var rightScale = MathBlockSquareScale.Of(rightSpan, MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Shift(
            LongerSecondCovariance(leftSpan, rightSpan, leftScale, rightScale),
            -MathBlockSquareScale.ExponentOf(leftScale) - MathBlockSquareScale.ExponentOf(rightScale));
    }

    // The covariance over the first argument's length where the second is longer. The second mean is that of the whole
    // second argument, as in 0.7.4. Only the public functions come here: a window's two sides have one length.
    internal static float LongerSecondCovariance(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan, float leftScale, float rightScale)
    {
        var leftMean = MathBlockSquareScale.ScaledSum(leftSpan, leftScale) / leftSpan.Length;
        var rightMean = MathBlockSquareScale.ScaledSum(rightSpan, rightScale) / rightSpan.Length;
        var sum = 0f;
        for (var index = 0; index < leftSpan.Length; index++)
            sum += (leftSpan[index] * leftScale - leftMean) * (rightSpan[index] * rightScale - rightMean);
        return sum / leftSpan.Length;
    }

    // Each side has its own scale, so that the products of a tiny side keep their bits, and both are taken out of the result.
    internal static float PopulationCovarianceSpan(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan)
    {
        var leftScale = MathBlockSquareScale.Of(leftSpan, MathBlockSquareScale.SlopeHighExponent);
        var rightScale = MathBlockSquareScale.Of(rightSpan[..leftSpan.Length], MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Shift(
            ScaledPopulationCovariance(leftSpan, rightSpan, leftScale, rightScale),
            -MathBlockSquareScale.ExponentOf(leftScale) - MathBlockSquareScale.ExponentOf(rightScale));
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
