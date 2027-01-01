namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceLeadValidV1 = new(
        "sequence.lead-valid@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 34,
        () => MathBlockSequenceShift.Create("sequence.lead-valid", lead: true, validity: true, Causality));
}
