namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarInverseHyperbolicTangentV1 = new(
        "scalar.inverse-hyperbolic-tangent@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 33,
        () => CreateDimensionlessUnary("scalar.inverse-hyperbolic-tangent", MathBlockScalar.InverseHyperbolicTangent, 0f, 0f));
}
