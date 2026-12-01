namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathHysteresisMaskedValidV1Block
    {
        internal const string Identity = "path.hysteresis-masked-valid@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => PathHysteresisMaskedValidV1BlockCpu.Create();
    }
}
