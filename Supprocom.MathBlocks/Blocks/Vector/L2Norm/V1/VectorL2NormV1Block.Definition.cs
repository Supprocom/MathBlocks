namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorL2NormV1 = new(
        "vector.l2-norm@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 18,
        () => CreateReduction("vector.l2-norm", MathBlockVectorMath.L2Norm, Math.Sqrt(30f), MathBlockTypeRules.VectorReduction));
}
