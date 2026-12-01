namespace Supprocom.MathBlocks;

internal static class PathReflectedCumulativeSumMaskedV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "path.reflected-cumulative-sum-masked", MathBlockMaskedExpansion.ReflectedCumulativeSum, validity: false, MathBlockCausalityInfo.Expanding);
}
