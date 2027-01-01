namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorMeanV1 = new(
        "vector.mean@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 23,
        () => CreateReduction("vector.mean", MathBlockVectorMath.Mean, 2.5f, MathBlockTypeRules.VectorReduction));
}
