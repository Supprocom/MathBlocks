namespace Supprocom.MathBlocks;

// The guards the operation definitions and the public functions share. The type-rule guards throw the exception the per-class
// copies threw. A value guard refuses a shape that does not fit with an ArgumentOutOfRangeException, which an operation turns
// into an invalid result, so an operation that calls a public function states no shape condition of its own.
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

    internal static void RequireSameShape(MathBlockMatrix left, MathBlockMatrix right, string parameter)
    {
        if (left.Rows != right.Rows || left.Columns != right.Columns)
            throw new ArgumentOutOfRangeException(parameter, "The matrices must have the same shape.");
    }

    internal static void RequireInnerDimensions(MathBlockMatrix left, MathBlockMatrix right, string parameter)
    {
        if (left.Columns != right.Rows)
            throw new ArgumentOutOfRangeException(parameter, "The inner matrix dimensions must be equal.");
    }

    internal static void RequireCount(int actual, int expected, string parameter)
    {
        if (actual != expected)
            throw new ArgumentOutOfRangeException(parameter, "The number of values does not fit the other input.");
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
