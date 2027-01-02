namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.page-rank@1</c> mathematical operation.</summary>
    public static float[] PageRank(MathBlockGraph graph, float damping, int iterations)
    {
        ArgumentNullException.ThrowIfNull(graph);
        var rank = new float[graph.VertexCount];
        PageRankSpan(graph, damping, iterations, rank, new float[graph.VertexCount], new float[graph.VertexCount]);
        return rank;
    }

    internal static void PageRankSpan(MathBlockGraph graph, float damping, int iterations, Span<float> rank, Span<float> next, Span<float> outgoing)
    {
        var count = graph.VertexCount;
        rank.Fill(1f / count);
        outgoing.Clear();
        foreach (var edge in graph)
            outgoing[edge.From] += edge.Weight;
        var baseShare = (1f - damping) / count;
        for (var iteration = 0; iteration < iterations; iteration++)
        {
            next.Fill(baseShare);
            var dangling = 0f;
            for (var vertex = 0; vertex < count; vertex++)
            {
                if (outgoing[vertex] == 0f)
                    dangling += rank[vertex];
            }

            var danglingShare = damping * dangling / count;
            for (var vertex = 0; vertex < count; vertex++)
                next[vertex] += danglingShare;
            foreach (var edge in graph)
                next[edge.To] += damping * rank[edge.From] * edge.Weight / outgoing[edge.From];
            next.CopyTo(rank);
        }
    }
}
