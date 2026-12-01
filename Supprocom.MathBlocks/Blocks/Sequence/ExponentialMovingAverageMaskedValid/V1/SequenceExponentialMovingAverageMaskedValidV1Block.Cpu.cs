namespace Supprocom.MathBlocks;

internal static class SequenceExponentialMovingAverageMaskedValidV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "sequence.exponential-moving-average-masked-valid", MathBlockMaskedExpansion.ExponentialMovingAverage, validity: true, MathBlockCausalityInfo.Expanding);
}
