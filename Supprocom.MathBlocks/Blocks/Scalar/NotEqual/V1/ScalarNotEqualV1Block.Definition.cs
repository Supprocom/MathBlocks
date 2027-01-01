namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarNotEqualV1 = new(
        "scalar.not-equal@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 45,
        () => ScalarNotEqualV1BlockCpu.Create());
}
