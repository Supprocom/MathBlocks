namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSignV1 = new(
        "vector.sign@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 41,
        () => CreateFromKernel("vector.sign", [MathBlockValue.Vector([-2f, 0f, 3f])], [-1f, 0f, 1f], DimensionlessVectorFromVector));
}
