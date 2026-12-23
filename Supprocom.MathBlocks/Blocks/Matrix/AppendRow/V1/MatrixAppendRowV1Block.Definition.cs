namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static class MatrixAppendRowV1Block
    {
        internal const string Identity = "matrix.append-row@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateAppendRow();
        private static MathBlockOperation CreateAppendRow() => MathBlockOperationFactory.Create("matrix.append-row", 2, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Vector);
            if (types[0].Unit != types[1].Unit || types[0].Columns != 0 && types[1].Rows != 0 && types[0].Columns != types[1].Rows)
                throw new InvalidOperationException("The matrix and row must have compatible types.");
            return MathBlockType.Matrix(types[0].Unit, types[0].Rows == 0 ? 0 : types[0].Rows + 1, types[0].Columns);
        }, inputs => inputs[1].AsVector().Count != inputs[0].AsMatrix().Columns ? MathBlockValue.Invalid(MathBlockType.Matrix(inputs[0].Type.Unit, inputs[0].Type.Rows == 0 ? 0 : inputs[0].Type.Rows + 1, inputs[0].Type.Columns), "The row length is not the number of columns.") : MathBlockValue.Matrix(MathBlockStructure.AppendRow(inputs[0].AsMatrix(), inputs[1].AsVector()), inputs[0].Type.Unit), [matrix, MathBlockValue.Vector([5f, 6f])], MathBlockValue.Matrix(new MathBlockMatrix(3, 2, [1f, 2f, 3f, 4f, 5f, 6f])), performanceIterations: 16);
    }
}
