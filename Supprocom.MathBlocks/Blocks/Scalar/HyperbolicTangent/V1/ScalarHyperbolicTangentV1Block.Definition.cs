namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarHyperbolicTangentV1 = new(
        "scalar.hyperbolic-tangent@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 30,
        () => CreateDimensionlessUnary("scalar.hyperbolic-tangent", MathBlockScalar.HyperbolicTangent, 0f, 0f));
}
