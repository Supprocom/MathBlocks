namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphTriangleCountV1 = new(
        "graph.triangle-count@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 11,
        () => CreateScalar("graph.triangle-count", graph => MathBlockGraphMath.TriangleCount(graph), triangle, 1f, DimensionlessGraphScalar));
}
