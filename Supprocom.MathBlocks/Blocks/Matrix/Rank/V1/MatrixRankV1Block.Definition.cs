namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixRankV1 = new(
        "matrix.rank@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 38,
        () => CreateScalarMatrixReduction("matrix.rank", value => MathBlockLinearAlgebra.Rank(value), matrixA, 2f, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            return MathBlockType.Scalar();
        }));
}
