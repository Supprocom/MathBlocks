namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsLinearInterceptV1 = new(
        "statistics.linear-intercept@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 7,
        () => CreateBinary("statistics.linear-intercept", MathBlockStatistics.LinearIntercept, 1f, InterceptType));
}
