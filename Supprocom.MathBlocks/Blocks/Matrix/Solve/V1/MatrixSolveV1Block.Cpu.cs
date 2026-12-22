
namespace Supprocom.MathBlocks;

public static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.solve@1</c> mathematical operation. A matrix that is not square, or a right side whose length is not the number of rows, is an <see cref="ArgumentException"/>.</summary>
    public static bool TrySolve(MathBlockMatrix matrix, IReadOnlyList<float> right, out float[] solution)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        ArgumentNullException.ThrowIfNull(right);
        var size = matrix.Rows;
        if (!MathBlockGuard.IsSquare(matrix))
            throw new ArgumentException("The matrix must be square.", nameof(matrix));
        if (right.Count != size)
            throw new ArgumentException("The right side must have one entry per row of the matrix.", nameof(right));
        var augmented = new float[size * (size + 1)];
        for (var row = 0; row < size; row++)
        {
            for (var column = 0; column < size; column++)
                augmented[row * (size + 1) + column] = matrix[row, column];
            augmented[row * (size + 1) + size] = right[row];
        }

        for (var pivot = 0; pivot < size; pivot++)
        {
            var pivotRow = pivot;
            for (var row = pivot + 1; row < size; row++)
                if (Math.Abs(augmented[row * (size + 1) + pivot]) > Math.Abs(augmented[pivotRow * (size + 1) + pivot]))
                    pivotRow = row;
            if (augmented[pivotRow * (size + 1) + pivot] == 0f)
            {
                solution = [];
                return false;
            }

            if (pivotRow != pivot)
                SwapRows(augmented, size + 1, pivot, pivotRow);
            var diagonal = augmented[pivot * (size + 1) + pivot];
            for (var column = pivot; column <= size; column++)
                augmented[pivot * (size + 1) + column] /= diagonal;
            for (var row = 0; row < size; row++)
            {
                if (row == pivot)
                    continue;
                var scale = augmented[row * (size + 1) + pivot];
                for (var column = pivot; column <= size; column++)
                    augmented[row * (size + 1) + column] -= scale * augmented[pivot * (size + 1) + column];
            }
        }

        solution = new float[size];
        for (var row = 0; row < size; row++)
            solution[row] = augmented[row * (size + 1) + size];
        return MathBlockCollectionPrimitives.All(solution, Math.IsFinite);
    }
}
