namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixTransposeV1 = new(
        "matrix.transpose@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 25,
        () => CreateUnaryMatrix("matrix.transpose", MathBlockLinearAlgebra.Transpose, new MathBlockMatrix(2, 2, [1f, 3f, 2f, 4f]), TransposeType));
}
