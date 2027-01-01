namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorNaturalLogarithmV1 = new(
        "vector.natural-logarithm@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 27,
        () => CreateFromKernel("vector.natural-logarithm", [MathBlockValue.Vector([1f, Math.E])], [0f, 1f], DimensionlessVector));
}
