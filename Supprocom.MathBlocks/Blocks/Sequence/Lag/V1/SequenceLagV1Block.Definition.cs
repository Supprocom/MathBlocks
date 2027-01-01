namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceLagV1 = new(
        "sequence.lag@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 35,
        () => MathBlockSequenceShift.Create("sequence.lag", lead: false, validity: false, Causality));
}
