namespace Supprocom.MathBlocks;

internal static class PathHysteresisMaskedV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "path.hysteresis-masked", MathBlockMaskedExpansion.Hysteresis, validity: false, MathBlockCausalityInfo.Expanding);
}
