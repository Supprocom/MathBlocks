namespace Supprocom.MathBlocks;

internal static class PathHysteresisMaskedValidV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "path.hysteresis-masked-valid", MathBlockMaskedExpansion.Hysteresis, validity: true, MathBlockCausalityInfo.Expanding);
}
