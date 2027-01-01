namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorMultiplyV1 = new(
        "vector.multiply@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 26,
        () => CreateFromKernel("vector.multiply", [sampleVector, secondVector], [4f, 6f, 6f, 4f], ProductVectors));
}
