namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorStandardizeV1 = new(
        "vector.standardize@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 46,
        () => CreateFromKernel("vector.standardize", [MathBlockValue.Vector([1f, 2f, 3f])], [-Math.Sqrt(1.5f), 0f, Math.Sqrt(1.5f)], DimensionlessVectorFromVector));
}
