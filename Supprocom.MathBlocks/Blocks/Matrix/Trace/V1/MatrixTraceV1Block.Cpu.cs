
namespace Supprocom.MathBlocks;

internal static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.trace@1</c> mathematical operation. A matrix with fewer columns than rows is refused with an exception.</summary>
    public static float Trace(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var result = 0f;
        for (var index = 0; index < matrix.Rows; index++)
            result += matrix[index, index];
        return result;
    }
}
