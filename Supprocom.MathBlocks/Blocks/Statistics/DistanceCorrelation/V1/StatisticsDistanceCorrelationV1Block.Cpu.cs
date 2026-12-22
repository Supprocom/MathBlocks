namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.distance-correlation@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float DistanceCorrelation(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireCount(right.Count, left.Count, nameof(right));
        var count = left.Count;
        var leftDistances = new float[count * count];
        var rightDistances = new float[count * count];
        // Each side has its own scale, and the ratio does not depend on either.
        var leftScaled = new float[count];
        var rightScaled = new float[count];
        _ = MathBlockSquareScale.Apply(MathBlockSpans.AsSpan(left), leftScaled);
        _ = MathBlockSquareScale.Apply(MathBlockSpans.AsSpanSecond(right), rightScaled);
        CenterDistanceMatrix(leftScaled, leftDistances);
        CenterDistanceMatrix(rightScaled, rightDistances);
        var covarianceSquare = 0f;
        var leftVarianceSquare = 0f;
        var rightVarianceSquare = 0f;
        for (var index = 0; index < leftDistances.Length; index++)
        {
            covarianceSquare += leftDistances[index] * rightDistances[index];
            leftVarianceSquare += leftDistances[index] * leftDistances[index];
            rightVarianceSquare += rightDistances[index] * rightDistances[index];
        }

        covarianceSquare /= count * count;
        leftVarianceSquare /= count * count;
        rightVarianceSquare /= count * count;
        // A moment or a product of the two variances that overflows would divide by an infinity and give a finite zero;
        // the result is then not finite (invalid).
        var denominator = Math.Sqrt(leftVarianceSquare * rightVarianceSquare);
        if (!Math.IsFinite(covarianceSquare) || !Math.IsFinite(leftVarianceSquare) || !Math.IsFinite(rightVarianceSquare) || !Math.IsFinite(denominator))
            return Math.NaN;
        return Math.Sqrt(covarianceSquare / denominator);
    }
}
