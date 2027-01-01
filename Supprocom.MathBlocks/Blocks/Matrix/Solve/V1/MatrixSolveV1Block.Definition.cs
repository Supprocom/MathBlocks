namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixSolveV1 = new(
        "matrix.solve@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Matrix, 41,
        () => CreateSolve());
    private static MathBlockOperation CreateSolve() => MathBlockOperationFactory.CreateKernel("matrix.solve", 2, SolveType, [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [2f, 0f, 0f, 4f])), MathBlockValue.Vector([4f, 8f])], MathBlockValue.Vector([2f, 2f]), performanceIterations: 8);
}
