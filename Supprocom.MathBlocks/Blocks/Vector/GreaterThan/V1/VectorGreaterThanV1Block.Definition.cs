namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorGreaterThanV1 = new(
        "vector.greater-than@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 15,
        () => CreateVectorComparison("vector.greater-than", [false, false, true, true]));
}
