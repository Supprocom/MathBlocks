namespace Supprocom.MathBlocks;

internal static class VectorCumulativeSumMaskedV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "vector.cumulative-sum-masked", MathBlockMaskedExpansion.CumulativeSum, validity: false, MathBlockCausalityInfo.Expanding);
}
