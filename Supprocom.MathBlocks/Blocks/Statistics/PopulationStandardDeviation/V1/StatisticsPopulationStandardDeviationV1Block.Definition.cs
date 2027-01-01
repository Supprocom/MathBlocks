namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsPopulationStandardDeviationV1 = new(
        "statistics.population-standard-deviation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 15,
        () => CreateUnary("statistics.population-standard-deviation", MathBlockStatistics.PopulationStandardDeviation, Math.Sqrt(1.25f), StandardDeviationType));
}
