namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature BooleanAndV1 = new(
        "boolean.and@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 50,
        () => BooleanAndV1BlockCpu.Create());
}
