namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsPopulationVarianceV1 = new(
        "statistics.population-variance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 16,
        () => CreateUnary("statistics.population-variance", MathBlockStatistics.PopulationVariance, 1.25f, VarianceType));
}
