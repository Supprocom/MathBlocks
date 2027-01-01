namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarRoundV1 = new(
        "scalar.round@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 36,
        () => MathBlockOperationFactory.ScalarUnary("scalar.round", MathBlockScalar.Round, 2.5f, 2f));
}
