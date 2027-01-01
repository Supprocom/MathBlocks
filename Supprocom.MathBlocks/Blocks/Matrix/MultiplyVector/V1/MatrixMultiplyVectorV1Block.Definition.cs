namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixMultiplyVectorV1 = new(
        "matrix.multiply-vector@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Matrix, 14,
        () => MatrixMultiplyVectorV1BlockCpu.Create());
}
