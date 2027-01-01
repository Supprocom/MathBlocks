namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationBinaryShannonEntropyV1 = new(
        "information.binary-shannon-entropy@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 5,
        () => CreateScalarUnary("information.binary-shannon-entropy", MathBlockProbability.BinaryShannonEntropy, fair, 1f));
}
