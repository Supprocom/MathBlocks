namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphUndirectedLaplacianV1 = new(
        "graph.undirected-laplacian@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 13,
        () => CreateMatrix("graph.undirected-laplacian", MathBlockGraphMath.UndirectedLaplacian, path, new MathBlockMatrix(3, 3, [1f, -1f, 0f, -1f, 3f, -2f, 0f, -2f, 2f])));
}
