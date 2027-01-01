namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSquareV1 = new(
        "vector.square@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 45,
        () => CreateFromKernel("vector.square", [MathBlockValue.Vector([1f, 2f, 3f])], [1f, 4f, 9f], SquareVector));
}
