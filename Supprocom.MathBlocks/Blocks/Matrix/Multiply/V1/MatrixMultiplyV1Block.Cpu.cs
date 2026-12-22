namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static class MatrixMultiplyV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateBinaryMatrix("matrix.multiply", (left, right) => left.Columns == right.Rows ? MathBlockLinearAlgebra.Multiply(left, right) : throw new ArgumentOutOfRangeException(nameof(right), "The inner matrix dimensions must be equal."), new MathBlockMatrix(2, 2, [4f, 4f, 10f, 8f]), MultiplyType);
    }
}
