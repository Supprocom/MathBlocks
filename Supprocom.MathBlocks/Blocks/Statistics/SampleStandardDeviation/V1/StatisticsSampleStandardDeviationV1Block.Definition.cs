namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsSampleStandardDeviationV1 = new(
        "statistics.sample-standard-deviation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 21,
        () => CreateUnary("statistics.sample-standard-deviation", MathBlockStatistics.SampleStandardDeviation, Math.Sqrt(5f / 3f), StandardDeviationType));
}
