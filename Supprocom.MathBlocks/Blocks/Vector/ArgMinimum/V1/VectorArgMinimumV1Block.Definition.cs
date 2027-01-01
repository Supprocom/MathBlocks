namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorArgMinimumV1 = new(
        "vector.arg-minimum@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 5,
        () => CreateReduction("vector.arg-minimum", values => MathBlockVectorMath.ArgMinimum(values), 0f, DimensionlessReductionType));
}
