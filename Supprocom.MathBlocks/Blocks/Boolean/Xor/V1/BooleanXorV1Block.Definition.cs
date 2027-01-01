namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature BooleanXorV1 = new(
        "boolean.xor@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 52,
        () => BooleanXorV1BlockCpu.Create());
}
