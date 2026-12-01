namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class SequenceExponentialMovingAverageMaskedValidV1Block
    {
        internal const string Identity = "sequence.exponential-moving-average-masked-valid@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => SequenceExponentialMovingAverageMaskedValidV1BlockCpu.Create();
    }
}
