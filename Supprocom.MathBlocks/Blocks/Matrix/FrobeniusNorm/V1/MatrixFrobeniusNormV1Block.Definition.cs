namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixFrobeniusNormV1 = new(
        "matrix.frobenius-norm@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 8,
        () => CreateScalarMatrixReduction("matrix.frobenius-norm", MathBlockLinearAlgebra.FrobeniusNorm, matrixA, Math.Sqrt(30f), FrobeniusNormType));
}
