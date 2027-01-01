namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceFirstTrueOffsetV1 = new(
        "sequence.first-true-offset@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 37,
        () => CreateFirstTrueOffset(false));
}
