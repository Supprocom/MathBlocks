namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathQuadraticVariationV1 = new(
        "path.quadratic-variation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 22,
        () => PathQuadraticVariationV1BlockCpu.Create());
}
