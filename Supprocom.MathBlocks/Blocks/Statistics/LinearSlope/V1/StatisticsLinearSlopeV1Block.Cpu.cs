namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.linear-slope@1</c> mathematical operation. A second argument shorter than the first is an <see cref="ArgumentException"/>. A longer one is accepted; its mean is taken over all of it.</summary>
    public static unsafe float LinearSlope(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(x);
        ArgumentNullException.ThrowIfNull(y);
        MathBlockGuard.RequireAtLeast(y.Count, x.Count, nameof(y));
        var xSpan = MathBlockSpans.AsSpan(x);
        var ySpan = MathBlockSpans.AsSpanSecond(y);
        if (ySpan.Length == xSpan.Length)
            return LinearSlopeSpan(xSpan, ySpan);
        // A longer second argument keeps its rule: its mean is taken over all of it.
        fixed (float* first = xSpan, second = ySpan)
        {
            float largest;
            float smallest;
            float sum;
            MathBlockPairMoments.LargestAndSum(first, xSpan.Length, &largest, &smallest, &sum);
            return MathBlockPairMoments.ScaledSlope(first, second, xSpan.Length, largest, sum, MathBlockPairMoments.Mean(second, ySpan.Length));
        }
    }

    // The span form of LinearSlope, shared with the window kernels.
    internal static unsafe float LinearSlopeSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        fixed (float* first = x, second = y[..x.Length])
            return MathBlockPairMoments.Slope(first, second, x.Length);
    }
}
