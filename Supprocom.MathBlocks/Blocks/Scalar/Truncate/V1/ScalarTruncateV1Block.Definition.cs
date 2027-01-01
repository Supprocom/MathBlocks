namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarTruncateV1 = new(
        "scalar.truncate@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 37,
        () => MathBlockOperationFactory.ScalarUnary("scalar.truncate", MathBlockScalar.Truncate, -2.75f, -2f));
}
