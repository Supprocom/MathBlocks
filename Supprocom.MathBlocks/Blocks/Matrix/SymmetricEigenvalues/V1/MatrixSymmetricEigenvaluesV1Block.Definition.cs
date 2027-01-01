namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixSymmetricEigenvaluesV1 = new(
        "matrix.symmetric-eigenvalues@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 43,
        () => MatrixSymmetricEigenvaluesV1BlockCpu.Create());
}
