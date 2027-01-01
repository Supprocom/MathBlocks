namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixGramV1 = new(
        "matrix.gram@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 9,
        () => CreateUnaryMatrix("matrix.gram", MathBlockLinearAlgebra.Gram, new MathBlockMatrix(2, 2, [10f, 14f, 14f, 20f]), GramType));
}
