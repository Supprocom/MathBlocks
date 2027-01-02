
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.schur-complement@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static MathBlockMatrix SchurComplement(MathBlockMatrix matrix, int retainedSize)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        MathBlockGuard.RequireSquare(matrix, nameof(matrix));
        var eliminatedSize = matrix.Rows - retainedSize;
        var leading = new float[retainedSize * retainedSize];
        var upper = new float[retainedSize * eliminatedSize];
        var lower = new float[eliminatedSize * retainedSize];
        var trailing = new float[eliminatedSize * eliminatedSize];
        for (var row = 0; row < matrix.Rows; row++)
        {
            for (var column = 0; column < matrix.Columns; column++)
            {
                if (row < retainedSize && column < retainedSize)
                    leading[row * retainedSize + column] = matrix[row, column];
                else if (row < retainedSize)
                    upper[row * eliminatedSize + column - retainedSize] = matrix[row, column];
                else if (column < retainedSize)
                    lower[(row - retainedSize) * retainedSize + column] = matrix[row, column];
                else
                    trailing[(row - retainedSize) * eliminatedSize + column - retainedSize] = matrix[row, column];
            }
        }

        var trailingMatrix = new MathBlockMatrix(eliminatedSize, eliminatedSize, trailing, true);
        if (!MathBlockLinearAlgebra.TryInverse(trailingMatrix, out var inverse))
            throw new ArithmeticException("The eliminated block is singular.");
        return MathBlockLinearAlgebra.Subtract(new MathBlockMatrix(retainedSize, retainedSize, leading, true), MathBlockLinearAlgebra.Multiply(MathBlockLinearAlgebra.Multiply(new MathBlockMatrix(retainedSize, eliminatedSize, upper, true), inverse), new MathBlockMatrix(eliminatedSize, retainedSize, lower, true)));
    }
}
