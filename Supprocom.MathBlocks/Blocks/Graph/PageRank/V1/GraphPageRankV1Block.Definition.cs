namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static class GraphPageRankV1Block
    {
        internal const string Identity = "graph.page-rank@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreatePageRank();
        private static MathBlockOperation CreatePageRank() => MathBlockOperationFactory.CreateDomain("graph.page-rank", 3, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Graph);
            MathBlockTypeRules.RequireDimensionless(types[0]);
            MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Scalar);
            MathBlockTypeRules.RequireKind(types[2], MathBlockValueKind.Scalar);
            MathBlockTypeRules.RequireDimensionless(types[1]);
            MathBlockTypeRules.RequireDimensionless(types[2]);
            return MathBlockType.Vector(length: types[0].Rows);
        }, (inputs, domain) =>
        {
            var graph = inputs[0].AsGraph();
            var damping = inputs[1].AsScalar();
            var iterations = inputs[2].AsScalar();
            return MathBlockCollectionPrimitives.Any(graph, edge => edge.Weight < 0f) ||
                   damping is < 0f or > MathBlockBounds.UnitMaximum ||
                   iterations != Math.Truncate(iterations) ||
                   iterations < MathBlockBounds.UnitMinimum ||
                   iterations > domain.Options.MaximumIterationCount
                ? MathBlockValue.Invalid(
                    MathBlockType.Vector(length: graph.VertexCount),
                    "The inputs are outside the operation domain.")
                : MathBlockValue.Vector(
                    MathBlockGraphMath.PageRank(graph, damping, (int)iterations),
                    default,
                    true);
        }, [MathBlockValue.Graph(new MathBlockGraph(2, [new(0, 1, 1f), new(1, 0, 1f)])), MathBlockValue.Scalar(0.85f), MathBlockValue.Scalar(20f)], MathBlockValue.Vector([0.5f, 0.5f]), 3e-5f, 2);
    }
}
