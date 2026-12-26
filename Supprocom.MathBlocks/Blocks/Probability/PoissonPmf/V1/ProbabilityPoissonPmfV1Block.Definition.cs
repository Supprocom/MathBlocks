namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class ProbabilityPoissonPmfV1Block
    {
        internal const string Identity = "probability.poisson-pmf@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreatePoisson("probability.poisson-pmf", MathBlockAdvanced.PoissonPmf, MathBlockScalar.Exponential(-2f), count: 0);
    }
}
