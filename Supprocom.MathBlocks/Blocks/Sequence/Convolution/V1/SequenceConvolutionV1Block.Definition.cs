namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature SequenceConvolutionV1 = new(
        "sequence.convolution@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 0,
        () => CreateConvolution());
    private static MathBlockOperation CreateConvolution() => MathBlockOperationFactory.Create("sequence.convolution", 2, ConvolutionType,
        inputs => MathBlockSpanKernels.EvaluateValue("sequence.convolution@1", ConvolutionType, inputs, MathBlockDomainOptions.Default),
        [MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([1f, 1f])], MathBlockValue.Vector([1f, 3f, 2f]), performanceIterations: 32);
}
