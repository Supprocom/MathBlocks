namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static readonly MathBlockFeature VectorArgMaximumV1 = new(
        "vector.arg-maximum@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 4,
        () => CreateReduction("vector.arg-maximum", values => MathBlockVectorMath.ArgMaximum(values), 3f, DimensionlessReductionType));
}
