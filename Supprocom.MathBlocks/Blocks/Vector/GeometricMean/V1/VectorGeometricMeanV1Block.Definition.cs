namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorGeometricMeanV1 = new(
        "vector.geometric-mean@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 14,
        () => CreateReduction("vector.geometric-mean", MathBlockVectorMath.GeometricMean, MathBlockScalar.Power(24f, 0.25f), MathBlockTypeRules.VectorReduction));
}
