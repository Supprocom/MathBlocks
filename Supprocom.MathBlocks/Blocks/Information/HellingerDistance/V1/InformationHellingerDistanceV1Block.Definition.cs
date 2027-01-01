namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationHellingerDistanceV1 = new(
        "information.hellinger-distance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 9,
        () => CreateDistributionBinary("information.hellinger-distance", MathBlockProbability.HellingerDistance, certain, fair, Math.Sqrt(1f - 1f / Math.Sqrt(2f))));
}
