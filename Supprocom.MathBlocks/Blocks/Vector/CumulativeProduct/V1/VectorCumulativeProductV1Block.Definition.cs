namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorCumulativeProductV1Block
    {
        internal const string Identity = "vector.cumulative-product@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => CreateFromKernel("vector.cumulative-product", [MathBlockValue.Vector([1f, 2f, 3f])], [1f, 2f, 6f], DimensionlessVector);
    }
}
