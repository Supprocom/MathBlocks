namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarAbsoluteV1 = new(
        "scalar.absolute@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 5,
        () => MathBlockOperationFactory.ScalarUnary("scalar.absolute", MathBlockScalar.Absolute, -3f, 3f));
}
