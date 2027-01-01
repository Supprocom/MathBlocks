namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature SpecialErrorFunctionV1 = new(
        "special.error-function@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 43,
        () => CreateDimensionlessUnary("special.error-function", MathBlockScalar.ErrorFunction, 0f, 0f));
}
