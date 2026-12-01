namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class SequenceExponentialMovingAverageMaskedV1Block
    {
        internal const string Identity = "sequence.exponential-moving-average-masked@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => SequenceExponentialMovingAverageMaskedV1BlockCpu.Create();
    }
}
