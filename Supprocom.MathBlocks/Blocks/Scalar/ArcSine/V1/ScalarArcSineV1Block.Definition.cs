namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarArcSineV1 = new(
        "scalar.arc-sine@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 24,
        () => CreateDimensionlessUnary("scalar.arc-sine", MathBlockScalar.ArcSine, 1f, Math.PI / 2f));
}
