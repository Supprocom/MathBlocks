namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsInterquartileRangeV1 = new(
        "statistics.interquartile-range@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 5,
        () => CreateUnary("statistics.interquartile-range", MathBlockStatistics.InterquartileRange, 1.5f, StandardDeviationType));
}
