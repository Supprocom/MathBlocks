namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorGeometricMeanV1Block
    {
        internal const string Identity = "vector.geometric-mean@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateReduction("vector.geometric-mean", MathBlockVectorMath.GeometricMean, MathBlockScalar.Power(24f, 0.25f), MathBlockTypeRules.VectorReduction);
    }
}
