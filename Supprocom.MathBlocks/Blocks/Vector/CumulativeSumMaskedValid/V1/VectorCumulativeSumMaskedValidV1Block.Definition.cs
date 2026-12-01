namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorCumulativeSumMaskedValidV1Block
    {
        internal const string Identity = "vector.cumulative-sum-masked-valid@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => VectorCumulativeSumMaskedValidV1BlockCpu.Create();
    }
}
