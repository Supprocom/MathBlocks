namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature SpecialBetaV1 = new(
        "special.beta@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 28,
        () => MathBlockOperationFactory.ScalarBinary("special.beta", MathBlockProbability.Beta, 2f, 3f, 1f / 12f, MathBlockTypeRules.DimensionlessBinaryScalar, 5e-4f));
}
