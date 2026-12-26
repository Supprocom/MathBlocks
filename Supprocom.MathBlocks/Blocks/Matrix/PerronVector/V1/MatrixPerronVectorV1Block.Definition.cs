namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class MatrixPerronVectorV1Block
    {
        internal const string Identity = "matrix.perron-vector@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreatePerronVector();
        private static MathBlockOperation CreatePerronVector() => MathBlockOperationFactory.CreateDomain("matrix.perron-vector", 2, PerronVectorType, (inputs, domain) => MathBlockSpanKernels.EvaluateValue("matrix.perron-vector@1", PerronVectorType, inputs, domain.Options), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 1f, 1f, 1f])), MathBlockValue.Scalar(32f)], MathBlockValue.Vector([0.5f, 0.5f]), performanceIterations: 2);
    }
}
