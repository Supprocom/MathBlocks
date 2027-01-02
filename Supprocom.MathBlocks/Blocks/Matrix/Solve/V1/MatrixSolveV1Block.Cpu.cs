
namespace Supprocom.MathBlocks;

internal static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.solve@1</c> mathematical operation. A matrix with fewer columns than rows, or a right side shorter than the number of rows, is an <see cref="ArgumentException"/>.</summary>
    public static bool TrySolve(MathBlockMatrix matrix, IReadOnlyList<float> right, out float[] solution)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        ArgumentNullException.ThrowIfNull(right);
        var size = matrix.Rows;
        MathBlockGuard.RequireNotTall(matrix, nameof(matrix));
        MathBlockGuard.RequireAtLeast(right.Count, size, nameof(right));
        var augmented = new float[size * (size + 1)];
        for (var row = 0; row < size; row++)
        {
            for (var column = 0; column < size; column++)
                augmented[row * (size + 1) + column] = matrix[row, column];
            augmented[row * (size + 1) + size] = right[row];
        }

        if (!TryEliminate(augmented, size))
        {
            solution = [];
            return false;
        }

        solution = new float[size];
        for (var row = 0; row < size; row++)
            solution[row] = augmented[row * (size + 1) + size];
        return MathBlockCollectionPrimitives.All(solution, Math.IsFinite);
    }

    // Gauss-Jordan elimination of a size by size + 1 augmented matrix; false when a pivot column holds only zeros.
    internal static bool TryEliminate(Span<float> augmented, int size)
    {
        var stride = size + 1;
        for (var pivot = 0; pivot < size; pivot++)
        {
            var pivotRow = pivot;
            for (var row = pivot + 1; row < size; row++)
            {
                if (Math.Abs(augmented[row * stride + pivot]) > Math.Abs(augmented[pivotRow * stride + pivot]))
                    pivotRow = row;
            }

            if (augmented[pivotRow * stride + pivot] == 0f)
                return false;
            if (pivotRow != pivot)
                SwapRows(augmented, stride, pivot, pivotRow);
            var diagonal = augmented[pivot * stride + pivot];
            for (var column = pivot; column <= size; column++)
                augmented[pivot * stride + column] /= diagonal;
            for (var row = 0; row < size; row++)
            {
                if (row == pivot)
                    continue;
                var scale = augmented[row * stride + pivot];
                for (var column = pivot; column <= size; column++)
                    augmented[row * stride + column] -= scale * augmented[pivot * stride + column];
            }
        }

        return true;
    }
}
