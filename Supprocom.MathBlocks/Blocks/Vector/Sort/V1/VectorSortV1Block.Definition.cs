namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorSortV1 = new(
        "vector.sort@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 43,
        () => CreateFromKernel("vector.sort", [MathBlockValue.Vector([3f, 1f, 2f])], [1f, 2f, 3f], SameVectorUnary));
}
