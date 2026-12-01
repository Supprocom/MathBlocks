namespace Supprocom.MathBlocks;

internal static class PathCumulativeDeviationMaskedValidV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "path.cumulative-deviation-masked-valid", MathBlockMaskedExpansion.CumulativeDeviation, validity: true, MathBlockCausalityInfo.Expanding);
}
