namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarLogOnePlusV1 = new(
        "scalar.log-one-plus@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 42,
        () => CreateDimensionlessUnary("scalar.log-one-plus", MathBlockScalar.LogOnePlus, 1f, MathBlockScalar.NaturalLogarithm(2f)));
}
