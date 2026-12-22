
namespace Supprocom.MathBlocks;

public static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.trace@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static float Trace(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        MathBlockGuard.RequireSquare(matrix, nameof(matrix));
        var result = 0f;
        for (var index = 0; index < matrix.Rows; index++)
            result += matrix[index, index];
        return result;
    }
}
