namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorCumulativeProductV1 = new(
        "vector.cumulative-product@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.Vector, 7,
        () => CreateFromKernel("vector.cumulative-product", [MathBlockValue.Vector([1f, 2f, 3f])], [1f, 2f, 6f], DimensionlessVector));
}
