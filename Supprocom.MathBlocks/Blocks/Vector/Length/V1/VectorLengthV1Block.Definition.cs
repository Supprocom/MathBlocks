namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorLengthV1 = new(
        "vector.length@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 19,
        () => VectorLengthV1BlockCpu.Create());
}
