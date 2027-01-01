namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationTotalVariationDistanceV1 = new(
        "information.total-variation-distance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 15,
        () => CreateDistributionBinary("information.total-variation-distance", MathBlockProbability.TotalVariationDistance, certain, fair, 0.5f));
}
