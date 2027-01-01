namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathMaximumRelativeDeclineV1 = new(
        "path.maximum-relative-decline@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 20,
        () => CreatePathScalar("path.maximum-relative-decline", MathBlockPath.MaximumRelativeDecline, MathBlockValue.Vector([1f, 2f, 1f]), 0.5f, DimensionlessPathScalar));
}
