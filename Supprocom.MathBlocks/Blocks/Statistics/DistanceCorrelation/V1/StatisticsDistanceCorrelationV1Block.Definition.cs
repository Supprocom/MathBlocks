namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsDistanceCorrelationV1 = new(
        "statistics.distance-correlation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 3,
        () => CreateBinaryWithSamples("statistics.distance-correlation", MathBlockStatistics.DistanceCorrelation, MathBlockValue.Vector([1f, 2f, 3f]), MathBlockValue.Vector([3f, 5f, 7f]), 1f, CorrelationType));
}
