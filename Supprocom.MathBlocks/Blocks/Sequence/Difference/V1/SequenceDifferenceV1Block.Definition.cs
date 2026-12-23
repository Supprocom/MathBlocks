namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class SequenceDifferenceV1Block
    {
        internal const string Identity = "sequence.difference@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => CreateDifference();
        private static MathBlockOperation CreateDifference() => WithConstantWindowLength(MathBlockOperationFactory.Create("sequence.difference", 2, VectorScalarVectorType,
            inputs => MathBlockSpanKernels.EvaluateValue("sequence.difference@1", VectorScalarVectorType, inputs, MathBlockDomainOptions.Default),
            [sampleVector, MathBlockValue.Scalar(1f)], MathBlockValue.Vector([1f, 1f, 1f]), performanceIterations: 64), retainedRows: 0);
    }
}
