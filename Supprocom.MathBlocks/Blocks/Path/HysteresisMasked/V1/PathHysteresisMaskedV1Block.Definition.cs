namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class PathHysteresisMaskedV1Block
    {
        internal const string Identity = "path.hysteresis-masked@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => PathHysteresisMaskedV1BlockCpu.Create();
    }
}
