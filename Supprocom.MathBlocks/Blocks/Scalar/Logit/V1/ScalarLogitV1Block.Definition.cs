namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarLogitV1 = new(
        "scalar.logit@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 40,
        () => CreateDimensionlessUnary("scalar.logit", MathBlockScalar.Logit, 0.5f, 0f));
}
