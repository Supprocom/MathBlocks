namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature MatrixPerronVectorV1 = new(
        "matrix.perron-vector@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 36,
        () => CreatePerronVector());
    private static MathBlockOperation CreatePerronVector() => MathBlockOperationFactory.CreateKernel("matrix.perron-vector", 2, PerronVectorType, [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 1f, 1f, 1f])), MathBlockValue.Scalar(32f)], MathBlockValue.Vector([0.5f, 0.5f]), performanceIterations: 2);
}
