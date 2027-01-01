namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarNaturalLogarithmV1 = new(
        "scalar.natural-logarithm@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 18,
        () => CreateDimensionlessUnary("scalar.natural-logarithm", MathBlockScalar.NaturalLogarithm, Math.E, 1f));
}
