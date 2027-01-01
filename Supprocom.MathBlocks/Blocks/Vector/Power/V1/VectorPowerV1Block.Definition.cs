namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorPowerV1 = new(
        "vector.power@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 32,
        () => CreateFromKernel("vector.power", [sampleVector, MathBlockValue.Scalar(2f)], [1f, 4f, 9f, 16f], DimensionlessVectorScalar));
}
