namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarEqualV1 = new(
        "scalar.equal@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 44,
        () => ScalarEqualV1BlockCpu.Create());
}
