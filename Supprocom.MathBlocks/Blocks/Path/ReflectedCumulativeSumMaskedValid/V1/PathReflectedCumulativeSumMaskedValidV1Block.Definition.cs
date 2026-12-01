namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathReflectedCumulativeSumMaskedValidV1Block
    {
        internal const string Identity = "path.reflected-cumulative-sum-masked-valid@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => PathReflectedCumulativeSumMaskedValidV1BlockCpu.Create();
    }
}
