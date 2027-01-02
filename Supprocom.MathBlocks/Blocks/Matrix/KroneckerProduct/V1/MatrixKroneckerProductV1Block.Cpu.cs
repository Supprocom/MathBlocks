
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>matrix.kronecker-product@1</c> mathematical operation.</summary>
    public static MathBlockMatrix KroneckerProduct(MathBlockMatrix left, MathBlockMatrix right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var rows = left.Rows * right.Rows;
        var columns = left.Columns * right.Columns;
        var result = new float[rows * columns];
        for (var leftRow = 0; leftRow < left.Rows; leftRow++)
        {
            for (var leftColumn = 0; leftColumn < left.Columns; leftColumn++)
            {
                for (var rightRow = 0; rightRow < right.Rows; rightRow++)
                {
                    for (var rightColumn = 0; rightColumn < right.Columns; rightColumn++)
                    {
                        var row = leftRow * right.Rows + rightRow;
                        var column = leftColumn * right.Columns + rightColumn;
                        result[row * columns + column] = left[leftRow, leftColumn] * right[rightRow, rightColumn];
                    }
                }
            }
        }

        return new MathBlockMatrix(rows, columns, result, true);
    }
}
