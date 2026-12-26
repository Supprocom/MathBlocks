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
        var leftMean = MathBlockSquareScale.Mean(leftSpan);
        var rightMean = MathBlockSquareScale.Mean(rightSpan);
        return MathBlockSquareScale.ScaleByPowerOfTwo(PairwiseCovariance(leftSpan, rightSpan, leftMean, rightMean, out var shift), -shift);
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

    // Computes mean((left[i] - leftMean) * (right[i] - rightMean) * 2^shift) over leftSpan.Length pairs. The power of two follows the largest
    // nonzero pair product and goes onto the larger operand of each pair, keeping tiny pairs intact when other pairs have a zero operand.
    internal static float PairwiseCovariance(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan, float leftMean, float rightMean, out int shift)
    {
        var hasProduct = false;
        var maxProductExponent = int.MinValue;
        var allFinite = true;
        for (var index = 0; index < leftSpan.Length; index++)
        {
            var leftDeviation = leftSpan[index] - leftMean;
            var rightDeviation = rightSpan[index] - rightMean;
            if (!float.IsFinite(leftDeviation) || !float.IsFinite(rightDeviation))
            {
                allFinite = false;
                break;
            }

            if (leftDeviation == 0f || rightDeviation == 0f)
                continue;
            var productExponent = MathBlockSquareScale.PairProductExponent(leftDeviation, rightDeviation);
            if (!hasProduct || productExponent > maxProductExponent)
            {
                maxProductExponent = productExponent;
                hasProduct = true;
            }
        }

        shift = allFinite && hasProduct ? MathBlockSquareScale.PairProductShift(maxProductExponent) : 0;
        var sum = 0f;
        for (var index = 0; index < leftSpan.Length; index++)
            sum += MathBlockSquareScale.ScalePairProduct(leftSpan[index] - leftMean, rightSpan[index] - rightMean, shift);
        return sum / leftSpan.Length;
    }

    internal static float PopulationCovarianceSpan(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan)
    {
        var rightSlice = rightSpan[..leftSpan.Length];
        var leftMean = MathBlockSquareScale.Mean(leftSpan);
        var rightMean = MathBlockSquareScale.Mean(rightSlice);
        return MathBlockSquareScale.ScaleByPowerOfTwo(PairwiseCovariance(leftSpan, rightSlice, leftMean, rightMean, out var shift), -shift);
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
