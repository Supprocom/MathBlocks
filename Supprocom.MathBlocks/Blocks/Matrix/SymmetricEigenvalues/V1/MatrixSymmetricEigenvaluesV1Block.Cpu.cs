namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static class MatrixSymmetricEigenvaluesV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateEigenvalues();
        private static MathBlockOperation CreateEigenvalues() => MathBlockOperationFactory.CreateDomain("matrix.symmetric-eigenvalues", 1, EigenvaluesType, (inputs, domain) => MathBlockSpanKernels.EvaluateValue("matrix.symmetric-eigenvalues@1", EigenvaluesType, inputs, domain.Options, domain), [symmetric], MathBlockValue.Vector([1f, 3f]), 3e-5f, 4);
    }
}
