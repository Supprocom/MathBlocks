namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathTotalVariationV1 = new(
        "path.total-variation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 29,
        () => CreatePathScalar("path.total-variation", MathBlockPath.TotalVariation, path, 6f, SameUnitScalar));
}
