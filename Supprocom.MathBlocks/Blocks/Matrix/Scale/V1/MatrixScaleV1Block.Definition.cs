namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixScaleV1 = new(
        "matrix.scale@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 20,
        () => CreateScale());
    private static MathBlockOperation CreateScale() => MathBlockOperationFactory.Create("matrix.scale", 2, MatrixScaleType, inputs => MathBlockValue.Matrix(MathBlockLinearAlgebra.Scale(inputs[0].AsMatrix(), inputs[1].AsScalar()), inputs[0].Type.Unit.Multiply(inputs[1].Type.Unit)), [matrixA, MathBlockValue.Scalar(2f)], MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [2f, 4f, 6f, 8f])), performanceIterations: 8);
}
