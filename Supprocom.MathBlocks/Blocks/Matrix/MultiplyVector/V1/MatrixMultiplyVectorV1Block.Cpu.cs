namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static class MatrixMultiplyVectorV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateMatrixVector();
        private static MathBlockOperation CreateMatrixVector() => MathBlockOperationFactory.CreateKernel("matrix.multiply-vector", 2, MatrixVectorType, [matrixA, MathBlockValue.Vector([1f, 2f])], MathBlockValue.Vector([5f, 11f]), performanceIterations: 8);
    }
}
