namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphUndirectedAdjacencyMatrixV1 = new(
        "graph.undirected-adjacency-matrix@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 12,
        () => CreateMatrix("graph.undirected-adjacency-matrix", MathBlockGraphMath.UndirectedAdjacencyMatrix, path, new MathBlockMatrix(3, 3, [0f, 1f, 0f, 1f, 0f, 2f, 0f, 2f, 0f])));
}
