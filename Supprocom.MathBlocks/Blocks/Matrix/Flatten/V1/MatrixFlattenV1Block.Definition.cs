namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixFlattenV1 = new(
        "matrix.flatten@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 7,
        () => MatrixFlattenV1BlockCpu.Create());
}
