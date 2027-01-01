namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixStackRowsV1 = new(
        "matrix.stack-rows@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Matrix, 21,
        () => CreateStackRows());
    private static MathBlockOperation CreateStackRows() => MathBlockOperationFactory.Create("matrix.stack-rows", 2, StackRowsType, inputs => inputs[0].AsVector().Count == inputs[1].AsVector().Count ? MathBlockValue.Matrix(MathBlockStructure.StackRows(inputs[0].AsVector(), inputs[1].AsVector()), inputs[0].Type.Unit) : MathBlockOperationFactory.Invalid(StackRowsType, inputs, "The inputs must have the same length."), [MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([3f, 4f])], matrix, performanceIterations: 16);

    private static MathBlockType StackRowsType(IReadOnlyList<MathBlockType> types)
    {
        var vectorType = MathBlockTypeRules.SameBinary(types, MathBlockValueKind.Vector);
        return MathBlockType.Matrix(vectorType.Unit, 2, vectorType.Rows);
    }
}
