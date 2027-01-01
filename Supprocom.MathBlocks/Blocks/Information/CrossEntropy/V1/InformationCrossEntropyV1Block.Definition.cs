namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationCrossEntropyV1 = new(
        "information.cross-entropy@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 7,
        () => CreateDistributionBinary("information.cross-entropy", MathBlockProbability.CrossEntropy, fair, fair, MathBlockScalar.NaturalLogarithm(2f), requireReferenceSupport: true));
}
