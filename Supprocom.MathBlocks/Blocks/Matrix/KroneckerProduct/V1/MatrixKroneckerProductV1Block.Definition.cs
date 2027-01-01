namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixKroneckerProductV1 = new(
        "matrix.kronecker-product@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 13,
        () => CreateKronecker());
    private static MathBlockOperation CreateKronecker() => MathBlockOperationFactory.Create("matrix.kronecker-product", 2, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Matrix);
        return MathBlockType.Matrix(types[0].Unit.Multiply(types[1].Unit), ProductOrUnknown(types[0].Rows, types[1].Rows), ProductOrUnknown(types[0].Columns, types[1].Columns));
    }, inputs => MathBlockValue.Matrix(MathBlockStructure.KroneckerProduct(inputs[0].AsMatrix(), inputs[1].AsMatrix()), inputs[0].Type.Unit.Multiply(inputs[1].Type.Unit)), [MathBlockValue.Matrix(new MathBlockMatrix(1, 2, [1f, 2f])), MathBlockValue.Matrix(new MathBlockMatrix(2, 1, [3f, 4f]))], MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [3f, 6f, 4f, 8f])), performanceIterations: 8);
}
