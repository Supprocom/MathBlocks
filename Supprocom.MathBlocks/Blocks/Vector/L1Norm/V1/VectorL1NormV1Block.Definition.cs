namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorL1NormV1 = new(
        "vector.l1-norm@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 17,
        () => CreateReduction("vector.l1-norm", MathBlockVectorMath.L1Norm, 10f, MathBlockTypeRules.VectorReduction));
}
