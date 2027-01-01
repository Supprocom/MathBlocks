namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixAddV1 = new(
        "matrix.add@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 0,
        () => CreateBinaryMatrix("matrix.add", MathBlockLinearAlgebra.Add, new MathBlockMatrix(2, 2, [3f, 2f, 4f, 6f]), SameMatrices));
}
