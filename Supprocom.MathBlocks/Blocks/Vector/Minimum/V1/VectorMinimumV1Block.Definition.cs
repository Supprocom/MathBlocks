namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorMinimumV1 = new(
        "vector.minimum@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 25,
        () => CreateReduction("vector.minimum", MathBlockVectorMath.Minimum, 1f, MathBlockTypeRules.VectorReduction));
}
