namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-covariance@1</c> mathematical operation.</summary>
    public static float PopulationCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var leftMean = MathBlockVectorMath.Mean(left);
        var rightMean = MathBlockVectorMath.Mean(right);
        var sum = 0f;
        if (MathBlockSpans.TryGet(left, out var leftSpan) && MathBlockSpans.TryGet(right, out var rightSpan) && rightSpan.Length >= leftSpan.Length)
        {
            for (var index = 0; index < leftSpan.Length; index++)
                sum += (leftSpan[index] - leftMean) * (rightSpan[index] - rightMean);
            return sum / leftSpan.Length;
        }

        for (var index = 0; index < left.Count; index++)
            sum += (left[index] - leftMean) * (right[index] - rightMean);
        return sum / left.Count;
    }
}
