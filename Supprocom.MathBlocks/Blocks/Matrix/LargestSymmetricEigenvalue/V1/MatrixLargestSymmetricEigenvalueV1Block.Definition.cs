namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixLargestSymmetricEigenvalueV1 = new(
        "matrix.largest-symmetric-eigenvalue@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 33,
        () => MatrixLargestSymmetricEigenvalueV1BlockCpu.Create());
}
