namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathPowerVariationV1 = new(
        "path.power-variation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 21,
        () => PathPowerVariationV1BlockCpu.Create());
}
