namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathReflectedCumulativeSumV1 = new(
        "path.reflected-cumulative-sum@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 24,
        () => CreatePathVector("path.reflected-cumulative-sum", MathBlockValue.Vector([-2f, 1f, 2f]), [0f, 1f, 3f], SameUnitVector));
}
