namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static readonly MathBlockFeature PathReflectedCumulativeSumMaskedV1 = new(
        "path.reflected-cumulative-sum-masked@1", MathBlockCausalityInfo.Expanding, MathBlockCudaFamily.SequencePath, 53,
        () => MathBlockPath.MaskedReflectedCumulativeSum());
}
