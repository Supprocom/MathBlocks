namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarExponentialV1 = new(
        "scalar.exponential@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 17,
        () => CreateDimensionlessUnary("scalar.exponential", MathBlockScalar.Exponential, 1f, Math.E));
}
