namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    /// <summary>Hyperbolic cosine. Finite up to |x| of about 89.415; beyond that the result overflows and the row is invalid.</summary>
    internal static readonly MathBlockFeature ScalarHyperbolicCosineV1 = new(
        "scalar.hyperbolic-cosine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 29,
        () => CreateDimensionlessUnary("scalar.hyperbolic-cosine", MathBlockScalar.HyperbolicCosine, 0f, 1f));
}
