
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.hankel@1</c> mathematical operation.</summary>
    public static MathBlockMatrix Hankel(IReadOnlyList<float> firstColumn, IReadOnlyList<float> lastRow)
    {
        ArgumentNullException.ThrowIfNull(firstColumn);
        ArgumentNullException.ThrowIfNull(lastRow);
        var sequence = MathBlockCollectionPrimitives.ConcatenateAfterFirst(firstColumn, lastRow);
        var result = new float[firstColumn.Count * lastRow.Count];
        for (var row = 0; row < firstColumn.Count; row++)
            for (var column = 0; column < lastRow.Count; column++)
                result[row * lastRow.Count + column] = sequence[row + column];
        return new MathBlockMatrix(firstColumn.Count, lastRow.Count, result, true);
    }
}
