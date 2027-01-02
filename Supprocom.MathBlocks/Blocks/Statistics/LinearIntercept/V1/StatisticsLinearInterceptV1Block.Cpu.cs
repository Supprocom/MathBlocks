namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.linear-intercept@1</c> mathematical operation.</summary>
    public static unsafe float LinearIntercept(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(y);
        ArgumentNullException.ThrowIfNull(x);
        MathBlockGuard.RequireAtLeast(y.Count, x.Count, nameof(y));
        var xSpan = MathBlockSpans.AsSpan(x);
        var ySpan = MathBlockSpans.AsSpanSecond(y);
        if (ySpan.Length == xSpan.Length)
            return LinearInterceptSpan(xSpan, ySpan);
        // A longer second argument keeps its rule: its mean is taken over all of it.
        fixed (float* first = xSpan, second = ySpan)
        {
            float largest;
            float smallest;
            float sum;
            MathBlockPairMoments.LargestAndSum(first, xSpan.Length, &largest, &smallest, &sum);
            return MathBlockPairMoments.ScaledIntercept(first, second, xSpan.Length, largest, sum, MathBlockPairMoments.Mean(second, ySpan.Length));
        }
    }

    // The span form of LinearIntercept, shared with the window kernels.
    internal static unsafe float LinearInterceptSpan(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        fixed (float* first = x, second = y[..x.Length])
            return MathBlockPairMoments.Intercept(first, second, x.Length);
    }
}
