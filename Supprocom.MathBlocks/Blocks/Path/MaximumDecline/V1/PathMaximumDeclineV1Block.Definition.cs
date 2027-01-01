namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathMaximumDeclineV1 = new(
        "path.maximum-decline@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 19,
        () => CreatePathScalar("path.maximum-decline", MathBlockPath.MaximumDecline, path, 1f, SameUnitScalar));
}
