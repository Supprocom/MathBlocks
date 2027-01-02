
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>matrix.diagonal@1</c> mathematical operation.</summary>
    public static float[] Diagonal(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var result = new float[Math.Min(matrix.Rows, matrix.Columns)];
        DiagonalSpan(matrix, result);
        return result;
    }

    internal static void DiagonalSpan(MathBlockMatrix matrix, Span<float> output)
    {
        for (var index = 0; index < output.Length; index++)
            output[index] = matrix[index, index];
    }
}
