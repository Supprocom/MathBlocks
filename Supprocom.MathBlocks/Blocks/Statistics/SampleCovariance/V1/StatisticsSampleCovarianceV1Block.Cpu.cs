namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.sample-covariance@1</c> mathematical operation.</summary>
    public static float SampleCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireCount(right.Count, left.Count, nameof(right));
        return SampleCovarianceSpan(MathBlockSpans.AsSpan(left), MathBlockSpans.AsSpanSecond(right));
    }

    // The span form of SampleCovariance, shared with the window kernels: count / (count - 1) is applied to the covariance of
    // the scaled values.
    internal static float SampleCovarianceSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var leftPower = MathBlockSquareScale.Power(left);
        var rightPower = MathBlockSquareScale.Power(right[..left.Length]);
        var scaled = ScaledPopulationCovariance(
            left, right, MathBlockSquareScale.OfPower(leftPower), MathBlockSquareScale.OfPower(rightPower));
        return Math.ScaleB(scaled * left.Length / (left.Length - 1f), -(leftPower + rightPower));
    }
}
