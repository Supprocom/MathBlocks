namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature InformationBhattacharyyaCoefficientV1 = new(
        "information.bhattacharyya-coefficient@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 4,
        () => CreateDistributionBinary("information.bhattacharyya-coefficient", MathBlockProbability.BhattacharyyaCoefficient, certain, fair, 1f / Math.Sqrt(2f)));
}
