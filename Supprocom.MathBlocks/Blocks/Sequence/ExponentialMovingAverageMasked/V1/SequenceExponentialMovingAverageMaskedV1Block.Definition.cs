namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceExponentialMovingAverageMaskedV1 = new(
        "sequence.exponential-moving-average-masked@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 45,
        () => MathBlockVectorMath.MaskedExponentialMovingAverage());
}
