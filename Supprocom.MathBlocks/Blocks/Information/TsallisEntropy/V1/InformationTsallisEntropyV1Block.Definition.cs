namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationTsallisEntropyV1 = new(
        "information.tsallis-entropy@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 16,
        () => CreateOrderedEntropy("information.tsallis-entropy", MathBlockProbability.TsallisEntropy, 2f, 0.5f));
}
