namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorMaximumV1 = new(
        "vector.maximum@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 22,
        () => CreateReduction("vector.maximum", MathBlockVectorMath.Maximum, 4f, MathBlockTypeRules.VectorReduction));
}
