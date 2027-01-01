namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    /// <summary>Hyperbolic sine. Finite up to |x| of about 89.415; beyond that the result overflows and the row is invalid.</summary>
    internal static readonly MathBlockFeature ScalarHyperbolicSineV1 = new(
        "scalar.hyperbolic-sine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 28,
        () => CreateDimensionlessUnary("scalar.hyperbolic-sine", MathBlockScalar.HyperbolicSine, 0f, 0f));
}
