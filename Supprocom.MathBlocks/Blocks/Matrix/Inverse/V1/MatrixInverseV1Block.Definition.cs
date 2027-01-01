namespace Supprocom.MathBlocks;

internal static partial class MatrixMathBlocks
{
    internal static readonly MathBlockFeature MatrixInverseV1 = new(
        "matrix.inverse@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 29,
        () => CreateInverse());
    private static MathBlockOperation CreateInverse() => MathBlockOperationFactory.Create("matrix.inverse", 1, InverseType, inputs => !MathBlockGuard.IsSquare(inputs[0].AsMatrix()) ? MathBlockOperationFactory.Invalid(InverseType, inputs, "The matrix is not square.") : MathBlockLinearAlgebra.TryInverse(inputs[0].AsMatrix(), out var inverse) ? MathBlockValue.Matrix(inverse, inputs[0].Type.Unit.Pow(new MathRational(-1))) : MathBlockValue.Invalid(MathBlockType.Matrix(inputs[0].Type.Unit.Pow(new MathRational(-1)), inputs[0].Type.Rows, inputs[0].Type.Columns), "The matrix is singular."), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [2f, 0f, 0f, 4f]))], MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [0.5f, 0f, 0f, 0.25f])), performanceIterations: 4);
}
