namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static class ProbabilityLogSumExpV1Block
    {
        internal const string Identity = "probability.log-sum-exp@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateScalarUnary("probability.log-sum-exp", MathBlockProbability.LogSumExp, MathBlockValue.Vector([0f, 0f]), MathBlockScalar.NaturalLogarithm(2f), requireDistribution: false);
    }
}
