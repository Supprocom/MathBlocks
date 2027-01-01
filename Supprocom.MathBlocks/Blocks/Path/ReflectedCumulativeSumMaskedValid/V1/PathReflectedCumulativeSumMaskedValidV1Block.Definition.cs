namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathReflectedCumulativeSumMaskedValidV1 = new(
        "path.reflected-cumulative-sum-masked-valid@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 54,
        () => MathBlockPath.MaskedReflectedCumulativeSumValid());
}
