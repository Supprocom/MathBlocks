namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorProductV1 = new(
        "vector.product@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 34,
        () => CreateReduction("vector.product", MathBlockVectorMath.Product, 24f, ProductReductionType));
}
