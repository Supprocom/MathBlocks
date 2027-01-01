namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ProbabilityPoissonPmfV1 = new(
        "probability.poisson-pmf@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Probability, 26,
        () => CreatePoisson("probability.poisson-pmf", MathBlockAdvanced.PoissonPmf, MathBlockScalar.Exponential(-2f), count: 0));
}
