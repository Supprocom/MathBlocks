namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixRowV1 = new(
        "matrix.row@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 19,
        () => MatrixRowV1BlockCpu.Create());
}
