namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorCumulativeSumMaskedV1Block
    {
        internal const string Identity = "vector.cumulative-sum-masked@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => VectorCumulativeSumMaskedV1BlockCpu.Create();
    }
}
