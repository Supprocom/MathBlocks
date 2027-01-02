
namespace Supprocom.MathBlocks;

internal static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.is-positive-definite@1</c> mathematical operation.</summary>
    public static bool IsPositiveDefinite(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        if (!IsSymmetric(matrix))
            return false;
        var size = matrix.Rows;
        var lower = new float[size * size];
        for (var row = 0; row < size; row++)
        {
            for (var column = 0; column <= row; column++)
            {
                var sum = matrix[row, column];
                for (var inner = 0; inner < column; inner++)
                    sum -= lower[row * size + inner] * lower[column * size + inner];
                if (row == column)
                {
                    if (sum <= 0f)
                        return false;
                    lower[row * size + column] = Math.Sqrt(sum);
                }
                else
                {
                    lower[row * size + column] = sum / lower[column * size + column];
                }
            }
        }

        return true;
    }
}
