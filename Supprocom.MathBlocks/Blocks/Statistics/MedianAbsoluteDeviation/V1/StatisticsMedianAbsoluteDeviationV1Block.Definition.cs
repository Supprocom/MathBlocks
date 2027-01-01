namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsMedianAbsoluteDeviationV1 = new(
        "statistics.median-absolute-deviation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 10,
        () => CreateUnary("statistics.median-absolute-deviation", MathBlockStatistics.MedianAbsoluteDeviation, 1f, StandardDeviationType));
}
