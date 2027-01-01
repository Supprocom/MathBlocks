namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarCommonLogarithmV1 = new(
        "scalar.common-logarithm@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 20,
        () => CreateDimensionlessUnary("scalar.common-logarithm", MathBlockScalar.CommonLogarithm, 100f, 2f));
}
