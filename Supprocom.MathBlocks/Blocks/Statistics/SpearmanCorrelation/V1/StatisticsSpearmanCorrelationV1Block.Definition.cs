namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsSpearmanCorrelationV1 = new(
        "statistics.spearman-correlation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 23,
        () => CreateBinary("statistics.spearman-correlation", MathBlockStatistics.SpearmanCorrelation, 1f, CorrelationType));
}
