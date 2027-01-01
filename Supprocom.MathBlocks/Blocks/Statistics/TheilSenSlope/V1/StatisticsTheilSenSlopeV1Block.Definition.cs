namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsTheilSenSlopeV1 = new(
        "statistics.theil-sen-slope@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 24,
        () => CreateBinary("statistics.theil-sen-slope", MathBlockStatistics.TheilSenSlope, 2f, SlopeType));
}
