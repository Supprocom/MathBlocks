namespace Supprocom.MathBlocks;

// The guards the operation definitions and the public functions share. The type-rule guards throw the exception the per-class
// copies threw. A public function accepts what 0.7.4 accepted: it has a guard only where .NET's bounds checks would not
// refuse in time. An operation therefore states its own shape condition and does not rely on the function to refuse.
internal static class MathBlockGuard
{
    internal static void RequireSquareMatrix(MathBlockType type)
    {
        MathBlockTypeRules.RequireKind(type, MathBlockValueKind.Matrix);
        if (type.Rows != 0 && type.Columns != 0 && type.Rows != type.Columns)
            throw new InvalidOperationException("The matrix must be square.");
    }

    internal static bool IsSquare(MathBlockMatrix matrix) => matrix.Rows == matrix.Columns;

    internal static void RequireSquare(MathBlockMatrix matrix, string parameter)
    {
        if (!IsSquare(matrix))
            throw new ArgumentOutOfRangeException(parameter, "The matrix must be square.");
    }

    internal static void RequireCount(int actual, int expected, string parameter)
    {
        if (actual != expected)
            throw new ArgumentOutOfRangeException(parameter, "The number of values does not fit the other input.");
    }

    // For a function that reads a square of the rows: fewer columns would fail only after working memory is reserved.
    internal static void RequireNotTall(MathBlockMatrix matrix, string parameter)
    {
        if (matrix.Columns < matrix.Rows)
            throw new ArgumentOutOfRangeException(parameter, "The matrix has fewer columns than rows.");
    }

    // A second argument may be longer than the first one needs: the extra values are not read.
    internal static void RequireAtLeast(int actual, int required, string parameter)
    {
        if (actual < required)
            throw new ArgumentOutOfRangeException(parameter, "The argument has too few values.");
    }

    internal static void RequireDimensionlessScalar(MathBlockType type)
    {
        MathBlockTypeRules.RequireKind(type, MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(type);
    }
}
