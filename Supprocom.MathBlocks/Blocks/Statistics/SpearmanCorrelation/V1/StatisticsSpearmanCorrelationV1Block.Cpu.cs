using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.spearman-correlation@1</c> mathematical operation.</summary>
    public static float SpearmanCorrelation(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var count = left.Count;
        if (right.Count != count)
        {
            // Preserve the exact index/length behaviour of PearsonCorrelation(Rank(left), Rank(right)).
            return PearsonCorrelation(MathBlockVectorMath.Rank(left), MathBlockVectorMath.Rank(right));
        }

        if (count == 0)
            return Math.NaN;

        if (MathBlockSpans.TryGet(left, out var leftSpan) && MathBlockSpans.TryGet(right, out var rightSpan))
            return SpearmanCorrelationSpan(leftSpan, rightSpan);

        var leftCopy = count <= 256 ? stackalloc float[count] : new float[count];
        var rightCopy = count <= 256 ? stackalloc float[count] : new float[count];
        for (var index = 0; index < count; index++)
        {
            leftCopy[index] = left[index];
            rightCopy[index] = right[index];
        }

        return SpearmanCorrelationSpan(leftCopy, rightCopy);
    }

    internal static float SpearmanCorrelationSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var count = left.Length;
        if (count == 0)
            return Math.NaN;
        if (count <= 256)
        {
            Span<int> indices = stackalloc int[count];
            Span<int> work = stackalloc int[count];
            Span<float> leftRanks = stackalloc float[count];
            Span<float> rightRanks = stackalloc float[count];
            MathBlockVectorMath.RankWithScratch(left, indices, work, leftRanks);
            MathBlockVectorMath.RankWithScratch(right, indices, work, rightRanks);
            return PearsonCorrelationOfRanksSpan(leftRanks, rightRanks);
        }

        var idx = MathBlockWindowScratch.Indices(count)[..count];
        var idxWork = MathBlockWindowScratch.IndexWork(count)[..count];
        var lRanks = MathBlockWindowScratch.LeftScratch(count)[..count];
        var rRanks = MathBlockWindowScratch.RightScratch(count)[..count];
        MathBlockVectorMath.RankWithScratch(left, idx, idxWork, lRanks);
        MathBlockVectorMath.RankWithScratch(right, idx, idxWork, rRanks);
        return PearsonCorrelationOfRanksSpan(lRanks, rRanks);
    }

    // Small finite-window fast path (count <= 16): counts exact 1-based midranks of both series simultaneously in
    // registers without touching thread-static scratch, then evaluates PearsonCorrelationOfRanksSpan.
    internal static float SpearmanSmallFiniteSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var count = left.Length;
        if (count == 0)
            return Math.NaN;
        Span<float> leftRanks = stackalloc float[16];
        Span<float> rightRanks = stackalloc float[16];
        for (var index = 0; index < count; index++)
        {
            var targetL = left[index];
            var targetR = right[index];
            var lowerL = 0;
            var equalL = 0;
            var lowerR = 0;
            var equalR = 0;
            for (var other = 0; other < count; other++)
            {
                var curL = left[other];
                var curR = right[other];
                var ltL = curL < targetL;
                var eqL = curL == targetL;
                var ltR = curR < targetR;
                var eqR = curR == targetR;
                lowerL += Unsafe.As<bool, byte>(ref ltL);
                equalL += Unsafe.As<bool, byte>(ref eqL);
                lowerR += Unsafe.As<bool, byte>(ref ltR);
                equalR += Unsafe.As<bool, byte>(ref eqR);
            }

            leftRanks[index] = lowerL + ((equalL + 1f) / 2f);
            rightRanks[index] = lowerR + ((equalR + 1f) / 2f);
        }

        return PearsonCorrelationOfRanksSpan(leftRanks[..count], rightRanks[..count]);
    }

    // Evaluates PearsonCorrelation on two 1-based midrank vectors produced by RankWithScratch / SpearmanSmallFiniteSpan.
    // For count <= 4,095 every partial sum of 1-based half-integer ranks is < 2^23 (exact in IEEE binary32 with zero
    // rounding), so SumSpan(ranks) / count equals (count + 1f) * 0.5f bit for bit; above 4,095 we run SumSpan explicitly.
    internal static float PearsonCorrelationOfRanksSpan(ReadOnlySpan<float> leftRanks, ReadOnlySpan<float> rightRanks)
    {
        var count = leftRanks.Length;
        float leftMean;
        float rightMean;
        if (count <= 4095)
        {
            leftMean = (count + 1f) * 0.5f;
            rightMean = leftMean;
        }
        else
        {
            leftMean = MathBlockVectorMath.SumSpan(leftRanks) / count;
            rightMean = MathBlockVectorMath.SumSpan(rightRanks) / count;
        }

        var leftVarianceSum = 0f;
        var rightVarianceSum = 0f;
        var covarianceSum = 0f;
        for (var index = 0; index < count; index++)
        {
            var leftDiff = leftRanks[index] - leftMean;
            var rightDiff = rightRanks[index] - rightMean;
            leftVarianceSum += leftDiff * leftDiff;
            rightVarianceSum += rightDiff * rightDiff;
            covarianceSum += leftDiff * rightDiff;
        }

        var leftVariance = leftVarianceSum / count;
        var rightVariance = rightVarianceSum / count;
        if (!Math.IsFinite(leftVariance) || !Math.IsFinite(rightVariance))
            return Math.NaN;
        var denominator = Math.Sqrt(leftVariance) * Math.Sqrt(rightVariance);
        if (!Math.IsFinite(denominator))
            return Math.NaN;
        var covariance = covarianceSum / count;
        return covariance / denominator;
    }
}
