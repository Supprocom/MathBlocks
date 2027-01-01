namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorPositivePartV1 = new(
        "vector.positive-part@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 31,
        () => CreateFromKernel("vector.positive-part", [MathBlockValue.Vector([-1f, 2f, -3f])], [0f, 2f, 0f], SameVectorUnary));
}
