namespace Supprocom.MathBlocks;

internal static class PathCumulativeDeviationMaskedV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "path.cumulative-deviation-masked", MathBlockMaskedExpansion.CumulativeDeviation, validity: false, MathBlockCausalityInfo.Expanding);
}
