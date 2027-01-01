namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationJensenShannonV1 = new(
        "information.jensen-shannon@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 10,
        () => CreateDistributionBinary("information.jensen-shannon", MathBlockProbability.JensenShannonDivergence, certain, fair, 0.21576155433883565f));
}
