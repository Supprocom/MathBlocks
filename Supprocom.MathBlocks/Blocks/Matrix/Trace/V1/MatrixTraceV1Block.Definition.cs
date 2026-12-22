namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static class MatrixTraceV1Block
    {
        internal const string Identity = "matrix.trace@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateScalarMatrixReduction("matrix.trace", matrix => matrix.Rows == matrix.Columns ? MathBlockLinearAlgebra.Trace(matrix) : throw new ArgumentOutOfRangeException(nameof(matrix), "The matrix must be square."), matrixA, 5f, TraceType);
    }
}
