namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorCumulativeSumMaskedValidV1 = new(
        "vector.cumulative-sum-masked-valid@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 48,
        () => MathBlockVectorMath.MaskedCumulativeSumValid());
}
