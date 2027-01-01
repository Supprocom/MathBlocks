namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorIndexV1 = new(
        "vector.index@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 16,
        () => VectorIndexV1BlockCpu.Create());
}
