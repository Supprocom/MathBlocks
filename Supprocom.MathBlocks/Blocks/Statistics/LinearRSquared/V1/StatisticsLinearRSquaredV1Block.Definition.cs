namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsLinearRSquaredV1 = new(
        "statistics.linear-r-squared@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 8,
        () => CreateBinary("statistics.linear-r-squared", MathBlockStatistics.LinearRSquared, 1f, CorrelationType));
}
