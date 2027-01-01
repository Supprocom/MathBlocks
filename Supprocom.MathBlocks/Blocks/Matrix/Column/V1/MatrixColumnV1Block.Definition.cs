namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixColumnV1 = new(
        "matrix.column@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 3,
        () => MatrixColumnV1BlockCpu.Create());
}
