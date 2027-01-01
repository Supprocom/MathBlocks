namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarLessThanV1 = new(
        "scalar.less-than@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 46,
        () => ScalarLessThanV1BlockCpu.Create());
}
