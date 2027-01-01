namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorXorV1 = new(
        "boolean-vector.xor@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 57,
        () => BooleanVectorXorV1BlockCpu.Create());
}
