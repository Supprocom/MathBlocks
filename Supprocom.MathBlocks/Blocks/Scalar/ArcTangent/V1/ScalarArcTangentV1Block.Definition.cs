namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarArcTangentV1 = new(
        "scalar.arc-tangent@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 26,
        () => CreateDimensionlessUnary("scalar.arc-tangent", MathBlockScalar.ArcTangent, 1f, Math.PI / 4f));
}
