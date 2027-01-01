namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature ProbabilityNormalCdfV1 = new(
        "probability.normal-cdf@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 23,
        () => MathBlockOperationFactory.ScalarUnary("probability.normal-cdf", MathBlockProbability.NormalCdf, 0f, 0.5f, MathBlockTypeRules.DimensionlessScalar, 2e-6f));
}
