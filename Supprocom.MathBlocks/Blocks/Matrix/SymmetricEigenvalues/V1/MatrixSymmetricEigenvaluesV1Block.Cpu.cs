namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static class MatrixSymmetricEigenvaluesV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateEigenvalues();
        private static MathBlockOperation CreateEigenvalues() => MathBlockOperationFactory.CreateKernel("matrix.symmetric-eigenvalues", 1, EigenvaluesType, [symmetric], MathBlockValue.Vector([1f, 3f]), 3e-5f, 4);
    }
}
