
namespace Supprocom.MathBlocks;

public static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>statistics.covariance-matrix@1</c> mathematical operation.</summary>
    public static MathBlockMatrix CovarianceMatrix(MathBlockMatrix observations)
    {
        ArgumentNullException.ThrowIfNull(observations);
        var rows = observations.Rows;
        var columns = observations.Columns;
        var span = observations.Span;
        var means = new float[columns];
        for (var column = 0; column < columns; column++)
            means[column] = MathBlockSquareScale.MeanColumn(span, rows, columns, column);
        var result = new float[columns * columns];
        for (var left = 0; left < columns; left++)
        {
            for (var right = left; right < columns; right++)
            {
                var covariance = PairwiseColumnCovariance(span, rows, columns, left, right, means[left], means[right]);
                result[left * columns + right] = covariance;
                result[right * columns + left] = covariance;
            }
        }

        return new MathBlockMatrix(columns, columns, result, true);
    }

    // Computes mean((obs[r, left] - leftMean) * (obs[r, right] - rightMean)) with the pair-product power of two applied onto the larger operand of each pair.
    private static float PairwiseColumnCovariance(ReadOnlySpan<float> values, int rows, int columns, int left, int right, float leftMean, float rightMean)
    {
        var hasProduct = false;
        var maxProductExponent = int.MinValue;
        var allFinite = true;
        for (var row = 0; row < rows; row++)
        {
            var offset = row * columns;
            var leftDeviation = values[offset + left] - leftMean;
            var rightDeviation = values[offset + right] - rightMean;
            if (!float.IsFinite(leftDeviation) || !float.IsFinite(rightDeviation))
            {
                allFinite = false;
                break;
            }

            if (leftDeviation == 0f || rightDeviation == 0f)
                continue;
            var productExponent = MathBlockSquareScale.PairProductExponent(leftDeviation, rightDeviation);
            if (!hasProduct || productExponent > maxProductExponent)
            {
                maxProductExponent = productExponent;
                hasProduct = true;
            }
        }

        var shift = allFinite && hasProduct ? MathBlockSquareScale.PairProductShift(maxProductExponent) : 0;
        var sum = 0f;
        for (var row = 0; row < rows; row++)
        {
            var offset = row * columns;
            sum += MathBlockSquareScale.ScalePairProduct(values[offset + left] - leftMean, values[offset + right] - rightMean, shift);
        }

        return MathBlockSquareScale.ScaleByPowerOfTwo(sum / rows, -shift);
    }
}
