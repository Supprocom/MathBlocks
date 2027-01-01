namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorReverseV1 = new(
        "vector.reverse@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.Vector, 38,
        () => CreateFromKernel("vector.reverse", [MathBlockValue.Vector([1f, 2f, 3f])], [3f, 2f, 1f], SameVectorUnary));
}
