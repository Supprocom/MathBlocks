namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationShannonEntropyV1 = new(
        "information.shannon-entropy@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 14,
        () => CreateScalarUnary("information.shannon-entropy", MathBlockProbability.ShannonEntropy, fair, MathBlockScalar.NaturalLogarithm(2f)));
}
