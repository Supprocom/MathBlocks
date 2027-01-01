namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsPopulationCovarianceV1 = new(
        "statistics.population-covariance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 12,
        () => CreateBinary("statistics.population-covariance", MathBlockStatistics.PopulationCovariance, 2.5f, CovarianceType));
}
