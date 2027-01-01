namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsWeightedMeanV1 = new(
        "statistics.weighted-mean@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 25,
        () => CreateWeighted("statistics.weighted-mean", MathBlockStatistics.WeightedMean, 3f, StandardDeviationType));
}
