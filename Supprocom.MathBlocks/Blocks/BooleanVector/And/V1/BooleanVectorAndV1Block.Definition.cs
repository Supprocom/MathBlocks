namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorAndV1 = new(
        "boolean-vector.and@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 51,
        () => BooleanVectorAndV1BlockCpu.Create());
}
