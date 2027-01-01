namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorNormalizeL2V1 = new(
        "vector.normalize-l2@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 29,
        () => CreateFromKernel("vector.normalize-l2", [MathBlockValue.Vector([3f, 4f])], [0.6f, 0.8f], DimensionlessVectorFromVector));
}
