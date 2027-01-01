namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceSumOverOffsetsV1 = new(
        "sequence.sum-over-offsets@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 39,
        () => CreateSumOverOffsets(false));
}
