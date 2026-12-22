
namespace Supprocom.MathBlocks;

public static partial class MathBlockStructure
{
    /// <summary>Computes the <c>matrix.append-row@1</c> mathematical operation. A row whose length is not the number of columns is an <see cref="ArgumentException"/>.</summary>
    public static MathBlockMatrix AppendRow(MathBlockMatrix matrix, IReadOnlyList<float> row)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        ArgumentNullException.ThrowIfNull(row);
        MathBlockGuard.RequireCount(row.Count, matrix.Columns, nameof(row));
        var result = new float[(matrix.Rows + 1) * matrix.Columns];
        for (var rowIndex = 0; rowIndex < matrix.Rows; rowIndex++)
            for (var column = 0; column < matrix.Columns; column++)
                result[rowIndex * matrix.Columns + column] = matrix[rowIndex, column];
        for (var column = 0; column < matrix.Columns; column++)
            result[matrix.Rows * matrix.Columns + column] = row[column];
        return new MathBlockMatrix(matrix.Rows + 1, matrix.Columns, result, true);
    }
}
