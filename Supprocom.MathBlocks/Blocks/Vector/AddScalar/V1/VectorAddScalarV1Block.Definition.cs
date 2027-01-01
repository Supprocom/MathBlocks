namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorAddScalarV1 = new(
        "vector.add-scalar@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 1,
        () => CreateFromKernel("vector.add-scalar", [sampleVector, MathBlockValue.Scalar(2f)], [3f, 4f, 5f, 6f], AddScalarType));
}
