namespace Supprocom.MathBlocks;

// The kernel of window.statistics.distance-correlation: doubly centred Euclidean distance moments with 2 * w floats
// of reused row-mean scratch (mirroring WindowModule.mathblocks_window_distance_correlation and matching
// MathBlockStatistics.DistanceCorrelation bit for bit in row-major order).
internal sealed class MathBlockWindowDistanceCorrelationKernel : MathBlockWindowPairSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var count = left.Length;
        // Each side has its own scale, as in the block.
        var leftScaled = MathBlockWindowScratch.Sorted(count);
        var rightScaled = MathBlockWindowScratch.SortWork(count);
        _ = MathBlockSquareScale.Apply(left, leftScaled);
        _ = MathBlockSquareScale.Apply(right, rightScaled);
        var leftMeans = MathBlockWindowScratch.LeftScratch(count)[..count];
        var rightMeans = MathBlockWindowScratch.RightScratch(count)[..count];
        var leftTotal = RowMeans(leftScaled, leftMeans);
        var rightTotal = RowMeans(rightScaled, rightMeans);
        var covarianceSquare = 0f;
        var leftVarianceSquare = 0f;
        var rightVarianceSquare = 0f;
        for (var row = 0; row < count; row++)
        {
            var leftRow = leftScaled[row];
            var rightRow = rightScaled[row];
            var leftRowMean = leftMeans[row];
            var rightRowMean = rightMeans[row];
            for (var column = 0; column < count; column++)
            {
                var leftCentered = Math.Abs(leftRow - leftScaled[column]) - (leftRowMean + leftMeans[column] - leftTotal);
                var rightCentered = Math.Abs(rightRow - rightScaled[column]) - (rightRowMean + rightMeans[column] - rightTotal);
                covarianceSquare += leftCentered * rightCentered;
                leftVarianceSquare += leftCentered * leftCentered;
                rightVarianceSquare += rightCentered * rightCentered;
            }
        }

        var squareCount = (float)(count * count);
        covarianceSquare /= squareCount;
        leftVarianceSquare /= squareCount;
        rightVarianceSquare /= squareCount;
        var denominator = Math.Sqrt(leftVarianceSquare * rightVarianceSquare);
        if (!Math.IsFinite(covarianceSquare) || !Math.IsFinite(leftVarianceSquare) || !Math.IsFinite(rightVarianceSquare) || !Math.IsFinite(denominator))
            return Math.NaN;
        return Math.Sqrt(covarianceSquare / denominator);
    }

    private static float RowMeans(ReadOnlySpan<float> values, Span<float> rowMeans)
    {
        var count = values.Length;
        var totalMean = 0f;
        for (var row = 0; row < count; row++)
        {
            var rowSum = 0f;
            var rowValue = values[row];
            for (var column = 0; column < count; column++)
            {
                var distance = Math.Abs(rowValue - values[column]);
                rowSum += distance;
                totalMean += distance;
            }

            rowMeans[row] = rowSum / count;
        }

        return totalMean / (count * count);
    }
}
