namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphPageRankV1 = new(
        "graph.page-rank@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 9,
        () => CreatePageRank());
    private static MathBlockType PageRankType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Graph);
        MathBlockTypeRules.RequireDimensionless(types[0]);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireKind(types[2], MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(types[1]);
        MathBlockTypeRules.RequireDimensionless(types[2]);
        return MathBlockType.Vector(length: types[0].Rows);
    }

    private static MathBlockOperation CreatePageRank() => MathBlockOperationFactory.CreateDomain("graph.page-rank", 3, PageRankType, (inputs, domain) => MathBlockSpanKernels.EvaluateValue("graph.page-rank@1", PageRankType, inputs, domain.Options), [MathBlockValue.Graph(new MathBlockGraph(2, [new(0, 1, 1f), new(1, 0, 1f)])), MathBlockValue.Scalar(0.85f), MathBlockValue.Scalar(20f)], MathBlockValue.Vector([0.5f, 0.5f]), 3e-5f, 2);
}
