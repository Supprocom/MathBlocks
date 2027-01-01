namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorAddV1 = new(
        "vector.add@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 2,
        () => CreateFromKernel("vector.add", [sampleVector, secondVector], [5f, 5f, 5f, 5f], SameVectors));
}
