namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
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

    // The covariance over the first argument's length where the second is longer. The second mean is that of the whole
    // second argument. Only the public function comes here: a window's two sides have one length.
    private static float LongerSecondCovariance(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan, float leftScale, float rightScale)
    {
        var leftMean = MathBlockSquareScale.ScaledSum(leftSpan, leftScale) / leftSpan.Length;
        var rightMean = MathBlockSquareScale.ScaledSum(rightSpan, rightScale) / rightSpan.Length;
        var sum = 0f;
        for (var index = 0; index < leftSpan.Length; index++)
            sum += (leftSpan[index] * leftScale - leftMean) * (rightSpan[index] * rightScale - rightMean);
        return sum / leftSpan.Length;
    }

    // The span form of PearsonCorrelation, shared with the window kernels.
    internal static unsafe float PearsonCorrelationSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        fixed (float* x = left, y = right[..left.Length])
            return MathBlockPairMoments.Correlation(x, y, left.Length);
    }
}
