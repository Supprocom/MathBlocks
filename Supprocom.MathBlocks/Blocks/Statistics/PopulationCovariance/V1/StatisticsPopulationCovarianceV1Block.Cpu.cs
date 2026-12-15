namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-covariance@1</c> mathematical operation.</summary>
    public static float PopulationCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var leftSpan = MathBlockSpans.AsSpan(left);
        var rightSpan = MathBlockSpans.AsSpanSecond(right);
        if (rightSpan.Length < leftSpan.Length)
            _ = right[leftSpan.Length - 1];
        return PopulationCovarianceSpan(leftSpan, rightSpan);
    }

    internal static float PopulationCovarianceSpan(ReadOnlySpan<float> leftSpan, ReadOnlySpan<float> rightSpan)
    {
        var leftMean = MathBlockVectorMath.MeanSpan(leftSpan);
        var rightMean = MathBlockVectorMath.MeanSpan(rightSpan);
        var sum = 0f;
        for (var index = 0; index < leftSpan.Length; index++)
            sum += (leftSpan[index] - leftMean) * (rightSpan[index] - rightMean);
        return sum / leftSpan.Length;
    }
}
