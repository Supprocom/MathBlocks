namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarSoftplusV1 = new(
        "scalar.softplus@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 41,
        () => CreateDimensionlessUnary("scalar.softplus", MathBlockScalar.Softplus, 0f, MathBlockScalar.NaturalLogarithm(2f)));
}
