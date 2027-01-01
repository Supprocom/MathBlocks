namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarSelectV1 = new(
        "scalar.select@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 54,
        () => ScalarSelectV1BlockCpu.Create());
}
