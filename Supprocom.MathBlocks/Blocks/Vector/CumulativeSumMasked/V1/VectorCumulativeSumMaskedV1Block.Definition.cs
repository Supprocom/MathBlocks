namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorCumulativeSumMaskedV1 = new(
        "vector.cumulative-sum-masked@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 47,
        () => MathBlockVectorMath.MaskedCumulativeSum());
}
