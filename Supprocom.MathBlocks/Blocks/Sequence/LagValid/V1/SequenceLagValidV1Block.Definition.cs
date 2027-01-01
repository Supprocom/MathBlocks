namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceLagValidV1 = new(
        "sequence.lag-valid@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 36,
        () => MathBlockSequenceShift.Create("sequence.lag-valid", lead: false, validity: true, Causality));
}
