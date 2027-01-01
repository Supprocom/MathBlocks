namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsPopulationSkewnessV1 = new(
        "statistics.population-skewness@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 14,
        () => CreateUnaryWithSample("statistics.population-skewness", MathBlockStatistics.PopulationSkewness, MathBlockValue.Vector([-1f, 0f, 1f]), 0f, DimensionlessStatisticType));
}
