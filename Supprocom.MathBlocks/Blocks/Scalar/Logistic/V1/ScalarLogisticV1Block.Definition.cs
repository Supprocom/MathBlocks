namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarLogisticV1 = new(
        "scalar.logistic@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 39,
        () => CreateDimensionlessUnary("scalar.logistic", MathBlockScalar.Logistic, 0f, 0.5f));
}
