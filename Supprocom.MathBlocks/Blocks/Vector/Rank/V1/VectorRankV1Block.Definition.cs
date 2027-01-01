namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorRankV1 = new(
        "vector.rank@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 36,
        () => CreateFromKernel("vector.rank", [MathBlockValue.Vector([20f, 10f, 20f])], [2.5f, 1f, 2.5f], DimensionlessVectorFromVector));
}
