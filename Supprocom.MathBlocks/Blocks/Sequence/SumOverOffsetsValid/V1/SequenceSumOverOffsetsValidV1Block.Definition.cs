namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceSumOverOffsetsValidV1 = new(
        "sequence.sum-over-offsets-valid@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 40,
        () => CreateSumOverOffsets(true));
}
