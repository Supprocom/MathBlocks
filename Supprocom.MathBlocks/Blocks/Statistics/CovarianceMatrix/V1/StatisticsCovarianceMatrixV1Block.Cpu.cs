
namespace Supprocom.MathBlocks;

public static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>statistics.covariance-matrix@1</c> mathematical operation.</summary>
    public static MathBlockMatrix CovarianceMatrix(MathBlockMatrix observations)
    {
        ArgumentNullException.ThrowIfNull(observations);
        var means = new float[observations.Columns];
        var powers = new int[observations.Columns];
        var scales = new float[observations.Columns];
        for (var column = 0; column < observations.Columns; column++)
        {
            var largest = 0f;
            for (var row = 0; row < observations.Rows; row++)
                largest = MathBlockSquareScale.Larger(largest, observations[row, column]);
            powers[column] = MathBlockSquareScale.Power(largest);
            scales[column] = MathBlockSquareScale.OfPower(powers[column]);
            for (var row = 0; row < observations.Rows; row++)
                means[column] += observations[row, column] * scales[column] / observations.Rows;
        }

        var result = new float[observations.Columns * observations.Columns];
        for (var left = 0; left < observations.Columns; left++)
        {
            for (var right = left; right < observations.Columns; right++)
            {
                var sum = 0f;
                for (var row = 0; row < observations.Rows; row++)
                    sum += (observations[row, left] * scales[left] - means[left]) * (observations[row, right] * scales[right] - means[right]);
                var covariance = Math.ScaleB(sum / observations.Rows, -(powers[left] + powers[right]));
                result[left * observations.Columns + right] = covariance;
                result[right * observations.Columns + left] = covariance;
            }
        }

        return new MathBlockMatrix(observations.Columns, observations.Columns, result, true);
    }
}
