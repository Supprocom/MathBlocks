using System.Buffers;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.kendall-tau-b@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float KendallTauB(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var count = left.Count;
        if (count <= MathBlockSampleSizes.Single)
            return Math.NaN;

        if (MathBlockSpans.TryGet(left, out var leftSpan) && MathBlockSpans.TryGet(right, out var rightSpan))
            return KendallTauBOfLength(leftSpan, rightSpan[..count]);

        var copyBuffer = ArrayPool<float>.Shared.Rent(checked(count * MathBlockSampleSizes.Pair));
        try
        {
            var leftCopy = copyBuffer.AsSpan(0, count);
            var rightCopy = copyBuffer.AsSpan(count, count);
            for (var index = 0; index < count; index++)
            {
                leftCopy[index] = left[index];
                rightCopy[index] = right[index];
            }

            return KendallTauBOfLength(leftCopy, rightCopy);
        }
        finally
        {
            ArrayPool<float>.Shared.Return(copyBuffer);
        }
    }

    // The working arrays of Knight's algorithm, rented from ArrayPool so every size takes one branchless path.
    private static float KendallTauBOfLength(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var count = left.Length;
        var indexBuffer = ArrayPool<int>.Shared.Rent(checked(count * MathBlockSampleSizes.Pair));
        try
        {
            var valueBuffer = ArrayPool<float>.Shared.Rent(checked(count * MathBlockSampleSizes.Pair));
            try
            {
                return KendallTauBSpan(
                    left,
                    right,
                    indexBuffer.AsSpan(0, count),
                    indexBuffer.AsSpan(count, count),
                    valueBuffer.AsSpan(0, count),
                    valueBuffer.AsSpan(count, count));
            }
            finally
            {
                ArrayPool<float>.Shared.Return(valueBuffer);
            }
        }
        finally
        {
            ArrayPool<int>.Shared.Return(indexBuffer);
        }
    }

    // Knight (1966) O(n log n) exact Kendall tau-b: orders pairs ascending by (left, right), counts exact 64-bit
    // left-only ties and joint ties, merge-sorts the ordered right values counting strict inversions (which equal
    // discordant pairs because equal-left groups have non-decreasing right values), counts right-only ties, and
    // derives concordant = totalPairs - jointTies - leftTies - rightTies - discordant.
    internal static float KendallTauBSpan(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        Span<int> indices,
        Span<int> indexWork,
        Span<float> yValues,
        Span<float> yWork)
    {
        var count = left.Length;
        if (count <= MathBlockSampleSizes.Single)
            return Math.NaN;

        MathBlockCollectionPrimitives.StableSortPairIndicesAscending(left, right, indices, indexWork);
        var (leftGroupPairs, jointTies) = GatherOrderedRightAndCountTies(left, right, indices, yValues, count);
        var leftTies = leftGroupPairs - jointTies;
        var discordant = MathBlockCollectionPrimitives.StableSortFloatsCountingInversions(yValues[..count], yWork);
        var rightTies = CountEqualRuns(yValues[..count]) - jointTies;

        var totalPairs = ((long)count * (count - 1L)) / 2L;
        var concordant = totalPairs - jointTies - leftTies - rightTies - discordant;
        return (concordant - discordant) / Math.Sqrt((float)(concordant + discordant + leftTies) * (concordant + discordant + rightTies));
    }

    private static (long LeftGroupPairs, long JointTies) GatherOrderedRightAndCountTies(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        ReadOnlySpan<int> indices,
        Span<float> yValues,
        int count)
    {
        long leftGroupPairs = 0;
        long jointTies = 0;
        var xRunStart = 0;
        var jointRunStart = 0;
        var xRunValue = left[indices[0]];
        var yJointValue = right[indices[0]];
        yValues[0] = yJointValue;
        for (var index = 1; index < count; index++)
        {
            var item = indices[index];
            var currentX = left[item];
            var currentY = right[item];
            yValues[index] = currentY;
            if (currentX != xRunValue)
            {
                leftGroupPairs += ChooseTwo(index - xRunStart);
                xRunStart = index;
                xRunValue = currentX;
                jointTies += ChooseTwo(index - jointRunStart);
                jointRunStart = index;
                yJointValue = currentY;
            }
            else if (currentY != yJointValue)
            {
                jointTies += ChooseTwo(index - jointRunStart);
                jointRunStart = index;
                yJointValue = currentY;
            }
        }

        leftGroupPairs += ChooseTwo(count - xRunStart);
        jointTies += ChooseTwo(count - jointRunStart);
        return (leftGroupPairs, jointTies);
    }

    private static long CountEqualRuns(ReadOnlySpan<float> sorted)
    {
        long pairs = 0;
        var runStart = 0;
        var runValue = sorted[0];
        for (var index = 1; index < sorted.Length; index++)
        {
            var current = sorted[index];
            if (current != runValue)
            {
                pairs += ChooseTwo(index - runStart);
                runStart = index;
                runValue = current;
            }
        }

        return pairs + ChooseTwo(sorted.Length - runStart);
    }

    private static long ChooseTwo(long count) => (count * (count - 1L)) / 2L;
}
