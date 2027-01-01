namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceFirstTrueOffsetValidV1 = new(
        "sequence.first-true-offset-valid@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 38,
        () => CreateFirstTrueOffset(true));
}
