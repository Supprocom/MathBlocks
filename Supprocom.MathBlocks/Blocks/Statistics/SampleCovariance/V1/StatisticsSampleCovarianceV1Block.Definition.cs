namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsSampleCovarianceV1 = new(
        "statistics.sample-covariance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 20,
        () => CreateBinary("statistics.sample-covariance", MathBlockStatistics.SampleCovariance, 10f / 3f, CovarianceType));
}
