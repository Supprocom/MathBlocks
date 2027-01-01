namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorLessThanV1 = new(
        "vector.less-than@1", MathBlockCausalityInfo.Pointwise, MathBlockCudaFamily.Vector, 20,
        () => CreateVectorComparison("vector.less-than", [true, true, false, false]));
}
