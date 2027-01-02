
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>matrix.row-sums@1</c> mathematical operation.</summary>
    public static float[] RowSums(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var result = new float[matrix.Rows];
        RowSumsSpan(matrix, result);
        return result;
    }

    internal static void RowSumsSpan(MathBlockMatrix matrix, Span<float> output)
    {
        for (var row = 0; row < matrix.Rows; row++)
        {
            var sum = 0f;
            for (var column = 0; column < matrix.Columns; column++)
                sum += matrix[row, column];
            output[row] = sum;
        }
    }
}
