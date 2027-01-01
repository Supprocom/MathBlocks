namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsSampleVarianceV1 = new(
        "statistics.sample-variance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 22,
        () => CreateUnary("statistics.sample-variance", MathBlockStatistics.SampleVariance, 5f / 3f, VarianceType));
}
