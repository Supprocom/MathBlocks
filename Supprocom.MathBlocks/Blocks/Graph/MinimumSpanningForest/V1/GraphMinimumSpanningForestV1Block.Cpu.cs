namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.minimum-spanning-forest@1</c> mathematical operation.</summary>
    public static MathBlockGraph MinimumSpanningForest(MathBlockGraph graph)
    {
        ArgumentNullException.ThrowIfNull(graph);
        return new MathBlockGraph(graph.VertexCount, MinimumSpanningEdges(graph.VertexCount, graph));
    }

    // Kruskal's forest over an edge list that a MathBlockGraph has not validated, so a caller can take a forest of
    // edges with non-finite weights and decide what such a forest means.
    internal static List<MathBlockGraphEdge> MinimumSpanningEdges(int vertexCount, IReadOnlyList<MathBlockGraphEdge> graph)
    {
        var parent = MathBlockCollectionPrimitives.Range(vertexCount);
        var rank = new byte[vertexCount];
        var selected = new List<MathBlockGraphEdge>();
        var edges = MathBlockCollectionPrimitives.SortedCopy(
            graph,
            (left, right) =>
            {
                if (left.Weight < right.Weight)
                    return -1;
                if (left.Weight > right.Weight)
                    return 1;
                if (left.From != right.From)
                    return left.From.CompareTo(right.From);
                return left.To.CompareTo(right.To);
            });
        for (var edgeIndex = 0; edgeIndex < edges.Length; edgeIndex++)
        {
            var edge = edges[edgeIndex];
            var left = Find(parent, edge.From);
            var right = Find(parent, edge.To);
            if (left == right)
                continue;
            if (rank[left] < rank[right])
                parent[left] = right;
            else if (rank[left] > rank[right])
                parent[right] = left;
            else
            {
                parent[right] = left;
                rank[left]++;
            }

            selected.Add(edge);
        }

        return selected;
    }
}
