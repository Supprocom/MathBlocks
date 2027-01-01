namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ProbabilityPoissonCdfV1 = new(
        "probability.poisson-cdf@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 25,
        () => CreatePoisson("probability.poisson-cdf", MathBlockAdvanced.PoissonCdf, 3f * MathBlockScalar.Exponential(-2f), count: 1));
}
