namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathTurningPointCountV1 = new(
        "path.turning-point-count@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 30,
        () => CreatePathScalar("path.turning-point-count", values => MathBlockPath.TurningPointCount(values), path, 2f, DimensionlessPathScalar));
}
