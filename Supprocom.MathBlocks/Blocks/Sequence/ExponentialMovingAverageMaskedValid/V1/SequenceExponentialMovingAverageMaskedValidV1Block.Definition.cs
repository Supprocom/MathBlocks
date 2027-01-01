namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceExponentialMovingAverageMaskedValidV1 = new(
        "sequence.exponential-moving-average-masked-valid@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 46,
        () => MathBlockVectorMath.MaskedExponentialMovingAverageValid());
}
