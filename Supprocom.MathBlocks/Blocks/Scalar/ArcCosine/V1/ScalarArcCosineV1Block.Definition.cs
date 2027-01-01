namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarArcCosineV1 = new(
        "scalar.arc-cosine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 25,
        () => CreateDimensionlessUnary("scalar.arc-cosine", MathBlockScalar.ArcCosine, -1f, Math.PI));
}
