namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature PointSetToMatrixV1 = new(
        "point-set.to-matrix@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 20,
        () => CreatePointSetToMatrix());
    private static MathBlockOperation CreatePointSetToMatrix() => MathBlockOperationFactory.Create("point-set.to-matrix", 1, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.PointSet);
        return MathBlockType.Matrix(types[0].Unit, types[0].Rows, 2);
    }, inputs => inputs[0].AsPointSet().Count > 0 ? MathBlockValue.Matrix(MathBlockStructure.PointSetToMatrix(inputs[0].AsPointSet()), inputs[0].Type.Unit) : MathBlockValue.Invalid(MathBlockType.Matrix(inputs[0].Type.Unit, columns: 2), "The point set is empty."), [MathBlockValue.PointSet(new MathBlockPointSet([new(1f, 2f), new(3f, 4f)]))], matrix, performanceIterations: 16);
}
