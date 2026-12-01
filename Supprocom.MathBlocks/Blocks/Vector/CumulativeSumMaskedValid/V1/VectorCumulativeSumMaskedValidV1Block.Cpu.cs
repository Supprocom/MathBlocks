namespace Supprocom.MathBlocks;

internal static class VectorCumulativeSumMaskedValidV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "vector.cumulative-sum-masked-valid", MathBlockMaskedExpansion.CumulativeSum, validity: true, MathBlockCausalityInfo.Expanding);
}
