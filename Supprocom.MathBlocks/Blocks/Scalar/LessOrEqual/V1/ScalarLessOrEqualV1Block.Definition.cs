namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarLessOrEqualV1 = new(
        "scalar.less-or-equal@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 47,
        () => ScalarLessOrEqualV1BlockCpu.Create());
}
