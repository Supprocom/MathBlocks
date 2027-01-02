
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.toeplitz@1</c> mathematical operation.</summary>
    public static MathBlockMatrix Toeplitz(IReadOnlyList<float> firstColumn, IReadOnlyList<float> firstRow)
    {
        ArgumentNullException.ThrowIfNull(firstColumn);
        ArgumentNullException.ThrowIfNull(firstRow);
        var result = new float[firstColumn.Count * firstRow.Count];
        for (var row = 0; row < firstColumn.Count; row++)
        {
            for (var column = 0; column < firstRow.Count; column++)
                result[row * firstRow.Count + column] = column >= row ? firstRow[column - row] : firstColumn[row - column];
        }

        return new MathBlockMatrix(firstColumn.Count, firstRow.Count, result, true);
    }
}
