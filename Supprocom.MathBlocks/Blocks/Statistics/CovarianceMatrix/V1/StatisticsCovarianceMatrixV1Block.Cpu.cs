
namespace Supprocom.MathBlocks;

internal static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>statistics.covariance-matrix@1</c> mathematical operation.</summary>
    public static unsafe MathBlockMatrix CovarianceMatrix(MathBlockMatrix observations)
    {
        ArgumentNullException.ThrowIfNull(observations);
        var rows = observations.Rows;
        var columns = observations.Columns;
        var span = observations.Span;
        var means = new float[columns];
        var result = new float[columns * columns];
        fixed (float* data = span)
        {
            for (var column = 0; column < columns; column++)
                means[column] = MathBlockPairMoments.MeanColumn(data, rows, columns, column);
            for (var left = 0; left < columns; left++)
            {
                for (var right = left; right < columns; right++)
                {
                    var covariance = MathBlockPairMoments.ScaledCovarianceAbout(data + left, data + right, rows, columns, means[left], means[right]);
                    result[left * columns + right] = covariance;
                    result[right * columns + left] = covariance;
                }
            }
        }

        return new MathBlockMatrix(columns, columns, result, true);
    }
}
