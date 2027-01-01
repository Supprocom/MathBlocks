namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature MatrixDiagonalV1 = new(
        "matrix.diagonal@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Matrix, 6,
        () => CreateDiagonal());
    private static MathBlockType DiagonalType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
        var length = types[0].Rows > 0 && types[0].Columns > 0 ? Math.Min(types[0].Rows, types[0].Columns) : 0;
        return MathBlockType.Vector(types[0].Unit, length);
    }

    private static MathBlockOperation CreateDiagonal() => MathBlockOperationFactory.CreateKernel("matrix.diagonal", 1, DiagonalType, [matrix], MathBlockValue.Vector([1f, 4f]), performanceIterations: 32);
}
