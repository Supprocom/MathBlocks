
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
                var scaled = MathBlockStatistics.PairwiseCovariance(span[left..], span[right..], rows, columns, means[left], means[right], out var shift, out _);
                var covariance = MathBlockSquareScale.ScaleByPowerOfTwo(scaled, -shift);
                result[left * columns + right] = covariance;
                result[right * columns + left] = covariance;
            }
        }

        return new MathBlockMatrix(columns, columns, result, true);
    }
}
