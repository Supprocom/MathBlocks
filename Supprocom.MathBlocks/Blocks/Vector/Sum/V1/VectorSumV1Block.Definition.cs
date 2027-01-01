namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSumV1 = new(
        "vector.sum@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 48,
        () => CreateReduction("vector.sum", MathBlockVectorMath.Sum, 10f, MathBlockTypeRules.VectorReduction));
}
