namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class SequenceConvolutionV1Block
    {
        internal const string Identity = "sequence.convolution@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => CreateConvolution();
        private static MathBlockOperation CreateConvolution() => MathBlockOperationFactory.Create("sequence.convolution", 2, ConvolutionType,
            inputs => MathBlockSpanKernels.EvaluateValue("sequence.convolution@1", ConvolutionType, inputs, MathBlockDomainOptions.Default),
            [MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([1f, 1f])], MathBlockValue.Vector([1f, 3f, 2f]), performanceIterations: 32);
    }
}
