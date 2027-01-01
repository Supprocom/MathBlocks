namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorConcatenateV1 = new(
        "vector.concatenate@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.Vector, 6,
        () => CreateFromKernel("vector.concatenate", [sampleVector, secondVector], [1f, 2f, 3f, 4f, 4f, 3f, 2f, 1f], ConcatenateType));
}
