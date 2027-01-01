namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static readonly MathBlockFeature BooleanNotV1 = new(
        "boolean.not@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Scalar, 53,
        () => BooleanNotV1BlockCpu.Create());
}
