namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorAddV1Block
    {
        internal const string Identity = "vector.add@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Pointwise;
        internal static MathBlockOperation Create() => CreateFromKernel("vector.add", [sampleVector, secondVector], [5f, 5f, 5f, 5f], SameVectors);
    }
}
