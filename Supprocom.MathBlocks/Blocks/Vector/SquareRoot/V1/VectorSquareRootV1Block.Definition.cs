namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSquareRootV1 = new(
        "vector.square-root@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 44,
        () => CreateFromKernel("vector.square-root", [MathBlockValue.Vector([1f, 4f, 9f])], [1f, 2f, 3f], SquareRootVector));
}
