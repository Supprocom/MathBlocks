namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceExponentialMovingAverageV1 = new(
        "sequence.exponential-moving-average@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 2,
        () => CreateEma());
    private static MathBlockOperation CreateEma() => MathBlockOperationFactory.Create("sequence.exponential-moving-average", 2, VectorScalarVectorType,
        inputs => MathBlockSpanKernels.EvaluateValue("sequence.exponential-moving-average@1", VectorScalarVectorType, inputs, MathBlockDomainOptions.Default),
        [sampleVector, MathBlockValue.Scalar(0.5f)], MathBlockValue.Vector([1f, 1.5f, 2.25f, 3.125f]), performanceIterations: 64);
}
