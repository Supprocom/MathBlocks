namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature ScalarGreaterThanV1 = new(
        "scalar.greater-than@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 48,
        () => ScalarGreaterThanV1BlockCpu.Create());
}
