namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationKullbackLeiblerV1 = new(
        "information.kullback-leibler@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 11,
        () => CreateDistributionBinary("information.kullback-leibler", MathBlockProbability.KullbackLeiblerDivergence, certain, fair, MathBlockScalar.NaturalLogarithm(2f), requireReferenceSupport: true));
}
