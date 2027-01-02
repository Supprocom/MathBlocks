namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-covariance@1</c> mathematical operation. A second argument shorter than the first is an <see cref="ArgumentException"/>. A longer one is accepted; its mean is taken over all of it.</summary>
    public static unsafe float PopulationCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireAtLeast(right.Count, left.Count, nameof(right));
        var leftSpan = MathBlockSpans.AsSpan(left);
        var rightSpan = MathBlockSpans.AsSpanSecond(right);
        if (rightSpan.Length == leftSpan.Length)
            return PopulationCovarianceSpan(leftSpan, rightSpan);
        // A longer second argument keeps its rule: its mean is taken over all of it.
        fixed (float* x = leftSpan, y = rightSpan)
            return MathBlockPairMoments.ScaledCovarianceAbout(
                x, y, leftSpan.Length, 1, MathBlockPairMoments.Mean(x, leftSpan.Length), MathBlockPairMoments.Mean(y, rightSpan.Length));
    }

    // The span form of PopulationCovariance, shared with the window kernels.
    internal static unsafe float PopulationCovarianceSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        fixed (float* x = left, y = right[..left.Length])
            return MathBlockPairMoments.Covariance(x, y, left.Length);
    }
}
