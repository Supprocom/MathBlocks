namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixSubtractV1 = new(
        "matrix.subtract@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 22,
        () => CreateBinaryMatrix("matrix.subtract", MathBlockLinearAlgebra.Subtract, new MathBlockMatrix(2, 2, [-1f, 2f, 2f, 2f]), SameMatrices));
}
