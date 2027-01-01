namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarNegateV1 = new(
        "scalar.negate@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 4,
        () => MathBlockOperationFactory.ScalarUnary("scalar.negate", MathBlockScalar.Negate, 3f, -3f));
}
