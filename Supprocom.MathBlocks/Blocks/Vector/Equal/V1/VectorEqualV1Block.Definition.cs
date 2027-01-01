namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorEqualV1 = new(
        "vector.equal@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 11,
        () => CreateVectorComparison("vector.equal", [false, false, false, false]));
}
