
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>tropical.min-plus-multiply@1</c> mathematical operation. A right matrix with fewer rows than the left one has columns is refused with an exception.</summary>
    public static MathBlockMatrix MinPlusMultiply(MathBlockMatrix left, MathBlockMatrix right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var result = MathBlockCollectionPrimitives.Repeat(
            Math.PositiveInfinity,
            left.Rows * right.Columns);
        for (var row = 0; row < left.Rows; row++)
            for (var column = 0; column < right.Columns; column++)
                for (var inner = 0; inner < left.Columns; inner++)
                    result[row * right.Columns + column] = Math.Min(result[row * right.Columns + column], left[row, inner] + right[inner, column]);
        return new MathBlockMatrix(left.Rows, right.Columns, result, true);
    }
}
