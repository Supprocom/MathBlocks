namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathReflectedCumulativeSumMaskedV1Block
    {
        internal const string Identity = "path.reflected-cumulative-sum-masked@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => PathReflectedCumulativeSumMaskedV1BlockCpu.Create();
    }
}
