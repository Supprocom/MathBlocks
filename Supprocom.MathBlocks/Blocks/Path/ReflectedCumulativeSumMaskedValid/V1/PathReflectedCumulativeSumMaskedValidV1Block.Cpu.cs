namespace Supprocom.MathBlocks;

internal static class PathReflectedCumulativeSumMaskedValidV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "path.reflected-cumulative-sum-masked-valid", MathBlockMaskedExpansion.ReflectedCumulativeSum, validity: true, MathBlockCausalityInfo.Expanding);
}
