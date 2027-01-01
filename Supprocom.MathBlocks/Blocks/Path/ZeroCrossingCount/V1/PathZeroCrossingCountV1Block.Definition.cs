namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathZeroCrossingCountV1 = new(
        "path.zero-crossing-count@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 31,
        () => CreatePathScalar("path.zero-crossing-count", values => MathBlockPath.ZeroCrossingCount(values), MathBlockValue.Vector([-1f, 2f, -3f]), 2f, DimensionlessPathScalar));
}
