namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceMaximumOverOffsetsValidV1 = new(
        "sequence.maximum-over-offsets-valid@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 42,
        () => CreateMaximumOverOffsets(true));
}
