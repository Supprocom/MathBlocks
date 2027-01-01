namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarBinaryLogarithmV1 = new(
        "scalar.binary-logarithm@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 19,
        () => CreateDimensionlessUnary("scalar.binary-logarithm", MathBlockScalar.BinaryLogarithm, 8f, 3f));
}
