namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsLinearSlopeV1 = new(
        "statistics.linear-slope@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 9,
        () => CreateBinary("statistics.linear-slope", MathBlockStatistics.LinearSlope, 2f, SlopeType));
}
