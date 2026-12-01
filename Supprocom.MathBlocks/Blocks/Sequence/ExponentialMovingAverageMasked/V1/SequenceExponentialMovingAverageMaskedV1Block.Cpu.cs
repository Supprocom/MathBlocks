namespace Supprocom.MathBlocks;

internal static class SequenceExponentialMovingAverageMaskedV1BlockCpu
{
    internal static MathBlockOperation Create() => MathBlockMaskedExpansion.Create(
        "sequence.exponential-moving-average-masked", MathBlockMaskedExpansion.ExponentialMovingAverage, validity: false, MathBlockCausalityInfo.Expanding);
}
