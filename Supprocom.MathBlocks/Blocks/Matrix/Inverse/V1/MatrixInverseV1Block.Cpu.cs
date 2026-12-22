using System.Diagnostics.CodeAnalysis;

namespace Supprocom.MathBlocks;

public static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.inverse@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static bool TryInverse(MathBlockMatrix matrix, [NotNullWhen(true)] out MathBlockMatrix? inverse)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var size = matrix.Rows;
        if (!MathBlockGuard.IsSquare(matrix))
            throw new ArgumentException("The matrix must be square.", nameof(matrix));
        var values = new float[size * size];
        var right = new float[size];
        for (var column = 0; column < size; column++)
        {
            for (var row = 0; row < right.Length; row++)
                right[row] = 0f;
            right[column] = 1f;
            if (!TrySolve(matrix, right, out var solution))
            {
                inverse = null;
                return false;
            }

            for (var row = 0; row < size; row++)
                values[row * size + column] = solution[row];
        }

        inverse = new MathBlockMatrix(size, size, values, true);
        return true;
    }
}
