
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>graph.to-directed-adjacency@1</c> mathematical operation.</summary>
    public static MathBlockMatrix DirectedAdjacencyFromGraph(MathBlockGraph graph)
    {
        ArgumentNullException.ThrowIfNull(graph);
        var values = new float[checked(graph.VertexCount * graph.VertexCount)];
        foreach (var edge in graph)
            values[edge.From * graph.VertexCount + edge.To] += edge.Weight;
        return new MathBlockMatrix(graph.VertexCount, graph.VertexCount, values, true);
    }
}
