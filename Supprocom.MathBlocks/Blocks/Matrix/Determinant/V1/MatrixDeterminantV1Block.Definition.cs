namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixDeterminantV1 = new(
        "matrix.determinant@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 26,
        () => CreateScalarMatrixReduction("matrix.determinant", MathBlockLinearAlgebra.Determinant, matrixA, -2f, DeterminantType, square: true));
}
