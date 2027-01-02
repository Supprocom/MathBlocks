namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.undirected-laplacian@1</c> mathematical operation.</summary>
    public static MathBlockMatrix UndirectedLaplacian(MathBlockGraph graph) => UndirectedLaplacian(graph, 1f);

    // The Laplacian of the graph with every weight multiplied by scale.
    internal static MathBlockMatrix UndirectedLaplacian(MathBlockGraph graph, float scale)
    {
        ArgumentNullException.ThrowIfNull(graph);
        var result = new float[checked(graph.VertexCount * graph.VertexCount)];
        foreach (var edge in graph)
        {
            var weight = edge.Weight * scale;
            result[edge.From * graph.VertexCount + edge.From] += weight;
            result[edge.To * graph.VertexCount + edge.To] += weight;
            result[edge.From * graph.VertexCount + edge.To] -= weight;
            result[edge.To * graph.VertexCount + edge.From] -= weight;
        }

        return new MathBlockMatrix(graph.VertexCount, graph.VertexCount, result, true);
    }
}
