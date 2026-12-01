namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathCumulativeDeviationMaskedV1Block
    {
        internal const string Identity = "path.cumulative-deviation-masked@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => PathCumulativeDeviationMaskedV1BlockCpu.Create();
    }
}
