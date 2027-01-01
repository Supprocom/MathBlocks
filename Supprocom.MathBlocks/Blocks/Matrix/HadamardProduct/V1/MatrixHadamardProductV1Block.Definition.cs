namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixHadamardProductV1 = new(
        "matrix.hadamard-product@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 10,
        () => CreateBinaryMatrix("matrix.hadamard-product", MathBlockLinearAlgebra.HadamardProduct, new MathBlockMatrix(2, 2, [2f, 0f, 3f, 8f]), HadamardType));
}
