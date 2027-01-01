namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature BooleanOrV1 = new(
        "boolean.or@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 51,
        () => BooleanOrV1BlockCpu.Create());
}
