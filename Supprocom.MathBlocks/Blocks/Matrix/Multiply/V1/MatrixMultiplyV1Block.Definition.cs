namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixMultiplyV1 = new(
        "matrix.multiply@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 15,
        () => MatrixMultiplyV1BlockCpu.Create());
}
