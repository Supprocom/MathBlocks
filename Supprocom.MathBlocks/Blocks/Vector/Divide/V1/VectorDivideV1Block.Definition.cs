namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorDivideV1 = new(
        "vector.divide@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 9,
        () => CreateFromKernel("vector.divide", [sampleVector, secondVector], [0.25f, 2f / 3f, 1.5f, 4f], QuotientVectors));
}
