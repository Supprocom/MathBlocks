namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature StatisticsCentralMomentV1 = new(
        "statistics.central-moment@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 1,
        () => CreateMoment("statistics.central-moment", MathBlockAdvanced.CentralMoment, 2f / 3f));
}
