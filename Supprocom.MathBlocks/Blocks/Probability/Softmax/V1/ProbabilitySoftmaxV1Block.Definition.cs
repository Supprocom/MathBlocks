namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature ProbabilitySoftmaxV1 = new(
        "probability.softmax@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 27,
        () => CreateVectorUnary("probability.softmax", MathBlockValue.Vector([0f, 0f]), [0.5f, 0.5f], requireDimensionlessInput: true));
}
