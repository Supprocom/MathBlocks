namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorScaleV1 = new(
        "vector.scale@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 39,
        () => CreateFromKernel("vector.scale", [sampleVector, MathBlockValue.Scalar(2f)], [2f, 4f, 6f, 8f], ScaleType));
}
