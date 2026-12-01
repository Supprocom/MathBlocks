namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathCumulativeDeviationMaskedValidV1Block
    {
        internal const string Identity = "path.cumulative-deviation-masked-valid@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => PathCumulativeDeviationMaskedValidV1BlockCpu.Create();
    }
}
