namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    // The domain is |x| <= 2^24 (MathBlockPrimitives.TrigonometricArgumentLimit); beyond it, and for NaN and the infinities, the result is NaN and the row is invalid.
    internal static readonly MathBlockFeature ScalarTangentV1 = new(
        "scalar.tangent@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 23,
        () => CreateDimensionlessUnary("scalar.tangent", MathBlockScalar.Tangent, Math.PI / 4f, 1f));
}
