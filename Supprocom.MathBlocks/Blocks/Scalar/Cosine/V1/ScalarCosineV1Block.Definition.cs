namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    // The domain is |x| <= 2^24 (MathBlockPrimitives.TrigonometricArgumentLimit); beyond it, and for NaN and the infinities, the result is NaN and the row is invalid.
    internal static readonly MathBlockFeature ScalarCosineV1 = new(
        "scalar.cosine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 22,
        () => CreateDimensionlessUnary("scalar.cosine", MathBlockScalar.Cosine, Math.PI, -1f));
}
