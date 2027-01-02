
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>matrix.column-sums@1</c> mathematical operation.</summary>
    public static float[] ColumnSums(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var result = new float[matrix.Columns];
        ColumnSumsSpan(matrix, result);
        return result;
    }

    internal static void ColumnSumsSpan(MathBlockMatrix matrix, Span<float> output)
    {
        output.Clear();
        for (var row = 0; row < matrix.Rows; row++)
            for (var column = 0; column < matrix.Columns; column++)
                output[column] += matrix[row, column];
    }
}
