namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.undirected-shortest-paths@1</c> mathematical operation.</summary>
    public static float[] UndirectedShortestPaths(MathBlockGraph graph, int source)
    {
        ArgumentNullException.ThrowIfNull(graph);
        var distances = new float[graph.VertexCount];
        UndirectedShortestPathsSpan(graph, source, distances, new bool[graph.VertexCount]);
        return distances;
    }

    internal static void UndirectedShortestPathsSpan(MathBlockGraph graph, int source, Span<float> distances, Span<bool> visited)
    {
        distances.Fill(Math.PositiveInfinity);
        visited.Clear();
        distances[source] = 0f;
        for (var iteration = 0; iteration < graph.VertexCount; iteration++)
        {
            var vertex = -1;
            var best = Math.PositiveInfinity;
            for (var candidate = 0; candidate < graph.VertexCount; candidate++)
            {
                if (!visited[candidate] && distances[candidate] < best)
                {
                    best = distances[candidate];
                    vertex = candidate;
                }
            }

            if (vertex < 0)
                break;
            visited[vertex] = true;
            foreach (var edge in graph)
            {
                var neighbor = edge.From == vertex ? edge.To : edge.To == vertex ? edge.From : -1;
                if (neighbor < 0)
                    continue;
                distances[neighbor] = Math.Min(distances[neighbor], distances[vertex] + edge.Weight);
            }
        }
    }
}
