namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class VectorDivideV1Block
    {
        internal const string Identity = "vector.divide@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Pointwise;
        internal static MathBlockOperation Create() => CreateFromKernel("vector.divide", [sampleVector, secondVector], [0.25f, 2f / 3f, 1.5f, 4f], QuotientVectors);
    }
}
