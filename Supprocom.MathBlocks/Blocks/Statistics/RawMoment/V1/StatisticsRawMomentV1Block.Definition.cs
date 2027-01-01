namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature StatisticsRawMomentV1 = new(
        "statistics.raw-moment@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 18,
        () => CreateMoment("statistics.raw-moment", MathBlockAdvanced.RawMoment, 14f / 3f));
}
