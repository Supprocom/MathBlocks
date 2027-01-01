namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsPopulationExcessKurtosisV1 = new(
        "statistics.population-excess-kurtosis@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 13,
        () => CreateUnaryWithSample("statistics.population-excess-kurtosis", MathBlockStatistics.PopulationExcessKurtosis, MathBlockValue.Vector([-1f, 1f]), -2f, DimensionlessStatisticType));
}
