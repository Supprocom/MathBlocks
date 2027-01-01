namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorCumulativeSumV1 = new(
        "vector.cumulative-sum@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.Vector, 8,
        () => CreateFromKernel("vector.cumulative-sum", [MathBlockValue.Vector([1f, 2f, 3f])], [1f, 3f, 6f], SameVectorUnary));
}
