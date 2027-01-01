namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixIsSymmetricV1 = new(
        "matrix.is-symmetric@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 31,
        () => MatrixIsSymmetricV1BlockCpu.Create());
}
