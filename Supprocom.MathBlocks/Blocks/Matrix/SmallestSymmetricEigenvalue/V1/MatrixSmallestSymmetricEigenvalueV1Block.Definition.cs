namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixSmallestSymmetricEigenvalueV1 = new(
        "matrix.smallest-symmetric-eigenvalue@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 40,
        () => MatrixSmallestSymmetricEigenvalueV1BlockCpu.Create());
}
