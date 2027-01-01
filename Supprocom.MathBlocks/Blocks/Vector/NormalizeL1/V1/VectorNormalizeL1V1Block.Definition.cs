namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorNormalizeL1V1 = new(
        "vector.normalize-l1@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 28,
        () => CreateFromKernel("vector.normalize-l1", [MathBlockValue.Vector([1f, 1f, 2f])], [0.25f, 0.25f, 0.5f], DimensionlessVectorFromVector));
}
