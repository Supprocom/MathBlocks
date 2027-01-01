namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationRenyiEntropyV1 = new(
        "information.renyi-entropy@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 13,
        () => CreateOrderedEntropy("information.renyi-entropy", MathBlockProbability.RenyiEntropy, 2f, MathBlockScalar.NaturalLogarithm(2f)));
}
