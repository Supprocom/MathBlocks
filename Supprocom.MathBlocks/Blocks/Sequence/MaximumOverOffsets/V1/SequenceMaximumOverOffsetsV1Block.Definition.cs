namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceMaximumOverOffsetsV1 = new(
        "sequence.maximum-over-offsets@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 41,
        () => CreateMaximumOverOffsets(false));
}
