namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixTraceV1 = new(
        "matrix.trace@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 24,
        () => CreateScalarMatrixReduction("matrix.trace", MathBlockLinearAlgebra.Trace, matrixA, 5f, TraceType, square: true));
}
