namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarInverseHyperbolicCosineV1 = new(
        "scalar.inverse-hyperbolic-cosine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 32,
        () => CreateDimensionlessUnary("scalar.inverse-hyperbolic-cosine", MathBlockScalar.InverseHyperbolicCosine, 1f, 0f));
}
