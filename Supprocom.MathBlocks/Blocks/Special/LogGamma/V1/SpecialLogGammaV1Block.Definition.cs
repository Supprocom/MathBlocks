namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature SpecialLogGammaV1 = new(
        "special.log-gamma@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 29,
        () => MathBlockOperationFactory.ScalarUnary("special.log-gamma", MathBlockProbability.LogGamma, 5f, MathBlockScalar.NaturalLogarithm(24f), MathBlockTypeRules.DimensionlessScalar, 5e-4f));
}
