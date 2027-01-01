namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorAbsoluteV1 = new(
        "vector.absolute@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 0,
        () => CreateFromKernel("vector.absolute", [MathBlockValue.Vector([-1f, 2f, -3f])], [1f, 2f, 3f], SameVectorUnary));
}
