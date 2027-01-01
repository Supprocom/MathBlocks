namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorExponentialV1 = new(
        "vector.exponential@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 12,
        () => CreateFromKernel("vector.exponential", [MathBlockValue.Vector([0f, 1f])], [1f, Math.E], DimensionlessVector));
}
