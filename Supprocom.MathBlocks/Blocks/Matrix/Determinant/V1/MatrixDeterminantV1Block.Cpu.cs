
namespace Supprocom.MathBlocks;

public static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.determinant@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static float Determinant(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        MathBlockGuard.RequireSquare(matrix, nameof(matrix));
        var values = matrix.ToArray();
        var size = matrix.Rows;
        var determinant = 1f;
        for (var pivot = 0; pivot < size; pivot++)
        {
            var pivotRow = pivot;
            for (var row = pivot + 1; row < size; row++)
                if (Math.Abs(values[row * size + pivot]) > Math.Abs(values[pivotRow * size + pivot]))
                    pivotRow = row;
            if (values[pivotRow * size + pivot] == 0f)
                return 0f;
            if (pivotRow != pivot)
            {
                SwapRows(values, size, pivot, pivotRow);
                determinant = -determinant;
            }

            var diagonal = values[pivot * size + pivot];
            determinant *= diagonal;
            for (var row = pivot + 1; row < size; row++)
            {
                var scale = values[row * size + pivot] / diagonal;
                for (var column = pivot + 1; column < size; column++)
                    values[row * size + column] -= scale * values[pivot * size + column];
            }
        }

        return determinant;
    }
}
