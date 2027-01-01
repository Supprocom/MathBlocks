namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsPearsonCorrelationV1 = new(
        "statistics.pearson-correlation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 11,
        () => CreateBinary("statistics.pearson-correlation", MathBlockStatistics.PearsonCorrelation, 1f, CorrelationType));
}
