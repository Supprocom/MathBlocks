namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature ProbabilityLogSumExpV1 = new(
        "probability.log-sum-exp@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 22,
        () => CreateScalarUnary("probability.log-sum-exp", MathBlockProbability.LogSumExp, MathBlockValue.Vector([0f, 0f]), MathBlockScalar.NaturalLogarithm(2f), requireDistribution: false));
}
