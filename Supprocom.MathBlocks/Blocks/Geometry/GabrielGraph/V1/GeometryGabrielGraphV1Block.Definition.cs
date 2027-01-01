namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature GeometryGabrielGraphV1 = new(
        "geometry.gabriel-graph@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 10,
        () => CreateGabrielGraph());
    private static MathBlockOperation CreateGabrielGraph() => MathBlockOperationFactory.Create("geometry.gabriel-graph", 1, GabrielType, inputs => inputs[0].AsPointSet().Count >= MathBlockSampleSizes.Pair ? MathBlockOperationFactory.Graph(MathBlockAdvanced.GabrielEdges(inputs[0].AsPointSet()), GabrielType, inputs) : MathBlockOperationFactory.Invalid(GabrielType, inputs, "The point set is too small."), [MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(1f, 0f), new(0f, 1f)]))], MathBlockValue.Graph(new MathBlockGraph(3, [new(0, 1, 1f), new(0, 2, 1f), new(1, 2, Math.Sqrt(2f))])), 3e-5f, 2);

    private static MathBlockType GabrielType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.PointSet);
        return MathBlockType.Graph(types[0].Unit, types[0].Rows);
    }
}
