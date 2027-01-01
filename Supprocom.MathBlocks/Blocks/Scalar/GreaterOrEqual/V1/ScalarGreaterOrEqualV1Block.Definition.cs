namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarGreaterOrEqualV1 = new(
        "scalar.greater-or-equal@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 49,
        () => ScalarGreaterOrEqualV1BlockCpu.Create());
}
