namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsKendallTauBV1 = new(
        "statistics.kendall-tau-b@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 6,
        () => CreateBinary("statistics.kendall-tau-b", MathBlockStatistics.KendallTauB, 1f, CorrelationType));
}
