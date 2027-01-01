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
        return MathBlockSquareScale.ScaleByPowerOfTwo(PairwiseCovariance(leftSpan, rightSpan, leftSpan.Length, 1, leftMean, rightMean, out var shift, out _), -shift);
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

    // Computes mean((left[i] - leftMean) * (right[i] - rightMean) * 2^shift) over count pairs, stride apart (1 for vectors, the column
    // count for matrix columns). The power of two follows the largest nonzero pair product and goes onto the larger operand of each pair,
    // keeping tiny pairs intact when other pairs have a zero operand. The plain products are summed with their largest magnitude; only a
    // largest magnitude that does not settle the shift at 0 reads the values again. leftSquares receives the sum of the squared left
    // deviations.
    internal static float PairwiseCovariance(
        ReadOnlySpan<float> leftSpan,
        ReadOnlySpan<float> rightSpan,
        int count,
        int stride,
        float leftMean,
        float rightMean,
        out int shift,
        out float leftSquares)
    {
        var largest = 0f;
        var sum = 0f;
        var squares = 0f;
        for (var index = 0; index < count; index++)
        {
            var leftDeviation = leftSpan[index * stride] - leftMean;
            var product = leftDeviation * (rightSpan[index * stride] - rightMean);
            sum += product;
            squares += leftDeviation * leftDeviation;
            var magnitude = Math.Abs(product);
            largest = magnitude > largest ? magnitude : largest;
        }

        leftSquares = squares;
        shift = MathBlockSquareScale.PairShiftIsZero(largest) ? 0 : ExactPairShift(leftSpan, rightSpan, count, stride, leftMean, rightMean);
        if (shift != 0)
        {
            sum = 0f;
            for (var index = 0; index < count; index++)
                sum += MathBlockSquareScale.ScalePairProduct(leftSpan[index * stride] - leftMean, rightSpan[index * stride] - rightMean, shift);
        }

        return sum / count;
    }

    // The shift of the largest exponent sum over the pairs with two nonzero deviations: 0 without such a pair or with a deviation that
    // is not finite.
    private static int ExactPairShift(
        ReadOnlySpan<float> leftSpan,
        ReadOnlySpan<float> rightSpan,
        int count,
        int stride,
        float leftMean,
        float rightMean)
    {
        var hasProduct = false;
        var maxProductExponent = int.MinValue;
        for (var index = 0; index < count; index++)
        {
            var leftDeviation = leftSpan[index * stride] - leftMean;
            var rightDeviation = rightSpan[index * stride] - rightMean;
            if (!float.IsFinite(leftDeviation) || !float.IsFinite(rightDeviation))
                return 0;
            if (leftDeviation == 0f || rightDeviation == 0f)
                continue;
            var productExponent = MathBlockSquareScale.PairProductExponent(leftDeviation, rightDeviation);
            if (!hasProduct || productExponent > maxProductExponent)
            {
                maxProductExponent = productExponent;
                hasProduct = true;
            }
        }

        return hasProduct ? MathBlockSquareScale.PairProductShift(maxProductExponent) : 0;
    }

    internal static float PopulationCovarianceSpan(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan)
    {
        var rightSlice = rightSpan[..leftSpan.Length];
        MathBlockSquareScale.LargestAndSums(leftSpan, rightSlice, out var leftLargest, out var rightLargest, out var leftSum, out var rightSum);
        var leftMean = MathBlockSquareScale.Mean(leftSpan, leftLargest, leftSum);
        var rightMean = MathBlockSquareScale.Mean(rightSlice, rightLargest, rightSum);
        return MathBlockSquareScale.ScaleByPowerOfTwo(PairwiseCovariance(leftSpan, rightSlice, leftSpan.Length, 1, leftMean, rightMean, out var shift, out _), -shift);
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
