namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarInverseHyperbolicSineV1 = new(
        "scalar.inverse-hyperbolic-sine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 31,
        () => CreateDimensionlessUnary("scalar.inverse-hyperbolic-sine", MathBlockScalar.InverseHyperbolicSine, 0f, 0f));
}
