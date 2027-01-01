namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixIsPositiveDefiniteV1 = new(
        "matrix.is-positive-definite@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 30,
        () => CreateBooleanMatrix("matrix.is-positive-definite", MathBlockLinearAlgebra.IsPositiveDefinite, symmetric, true));
}
