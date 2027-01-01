namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceLeadV1 = new(
        "sequence.lead@1", MathBlockCausalityInfo.Forward, MathBlockCudaFamily.SequencePath, 33,
        () => MathBlockSequenceShift.Create("sequence.lead", lead: true, validity: false, Causality));
}
