namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature BooleanVectorOrV1 = new(
        "boolean-vector.or@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 54,
        () => BooleanVectorOrV1BlockCpu.Create());
}
