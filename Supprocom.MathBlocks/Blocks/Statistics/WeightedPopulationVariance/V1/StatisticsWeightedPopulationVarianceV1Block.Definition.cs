namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsWeightedPopulationVarianceV1 = new(
        "statistics.weighted-population-variance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 26,
        () => CreateWeighted("statistics.weighted-population-variance", MathBlockStatistics.WeightedPopulationVariance, 1f, VarianceType));
}
