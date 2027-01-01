namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorNotV1 = new(
        "boolean-vector.not@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 53,
        () => BooleanVectorNotV1BlockCpu.Create());
}
