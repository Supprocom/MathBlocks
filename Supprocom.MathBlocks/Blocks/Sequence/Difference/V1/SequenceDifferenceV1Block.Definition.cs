namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceDifferenceV1 = new(
        "sequence.difference@1", MathBlockCausalityInfo.Lagged(1), MathBlockCudaFamily.SequencePath, 1,
        () => CreateDifference());
    private static MathBlockOperation CreateDifference() => WithConstantWindowLength(MathBlockOperationFactory.Create("sequence.difference", 2, VectorScalarVectorType,
        inputs => MathBlockSpanKernels.EvaluateValue("sequence.difference@1", VectorScalarVectorType, inputs, MathBlockDomainOptions.Default),
        [sampleVector, MathBlockValue.Scalar(1f)], MathBlockValue.Vector([1f, 1f, 1f]), performanceIterations: 64), retainedRows: 0);
}
