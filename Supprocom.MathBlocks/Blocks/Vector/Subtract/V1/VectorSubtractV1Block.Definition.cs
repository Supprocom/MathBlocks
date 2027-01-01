namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSubtractV1 = new(
        "vector.subtract@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 47,
        () => CreateFromKernel("vector.subtract", [sampleVector, secondVector], [-3f, -1f, 1f, 3f], SameVectors));
}
