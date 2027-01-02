namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.weighted-degree@1</c> mathematical operation.</summary>
    public static float[] WeightedDegree(MathBlockGraph graph)
    {
        ArgumentNullException.ThrowIfNull(graph);
        var result = new float[graph.VertexCount];
        WeightedDegreeSpan(graph, result);
        return result;
    }

    internal static void WeightedDegreeSpan(MathBlockGraph graph, Span<float> output)
    {
        output.Clear();
        foreach (var edge in graph)
        {
            output[edge.From] += edge.Weight;
            output[edge.To] += edge.Weight;
        }
    }
}
