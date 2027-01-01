namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    // The domain is |x| <= 2^24 (MathBlockPrimitives.TrigonometricArgumentLimit); beyond it, and for NaN and the infinities, the result is NaN and the row is invalid.
    internal static readonly MathBlockFeature ScalarSineV1 = new(
        "scalar.sine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 21,
        () => CreateDimensionlessUnary("scalar.sine", MathBlockScalar.Sine, Math.PI / 2f, 1f));
}
