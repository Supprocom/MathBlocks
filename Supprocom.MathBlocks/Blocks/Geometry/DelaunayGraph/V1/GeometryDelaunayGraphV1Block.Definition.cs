namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static class GeometryDelaunayGraphV1Block
    {
        internal const string Identity = "geometry.delaunay-graph@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateDelaunay();
        private static MathBlockOperation CreateDelaunay() => MathBlockOperationFactory.Create("geometry.delaunay-graph", 1, DelaunayType, inputs => inputs[0].AsPointSet().Count >= MathBlockSampleSizes.Pair ? MathBlockOperationFactory.Graph(MathBlockGeometry.DelaunayEdges(inputs[0].AsPointSet()), DelaunayType, inputs) : MathBlockOperationFactory.Invalid(DelaunayType, inputs, "The operation requires at least two points."), [MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(1f, 0f), new(0f, 1f)]))], MathBlockValue.Graph(new MathBlockGraph(3, [new(0, 1, 1f), new(0, 2, 1f), new(1, 2, Math.Sqrt(2f))])), 3e-5f, 2);

        private static MathBlockType DelaunayType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.PointSet);
            return MathBlockType.Graph(types[0].Unit, types[0].Rows);
        }
    }
}
