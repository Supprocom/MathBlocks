namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorMedianV1 = new(
        "vector.median@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 24,
        () => CreateReduction("vector.median", MathBlockVectorMath.Median, 2.5f, MathBlockTypeRules.VectorReduction));
}
