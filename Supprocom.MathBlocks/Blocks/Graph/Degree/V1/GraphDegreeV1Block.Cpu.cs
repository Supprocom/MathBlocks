namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.degree@1</c> mathematical operation.</summary>
    public static float[] Degree(MathBlockGraph graph)
    {
        ArgumentNullException.ThrowIfNull(graph);
        var result = new float[graph.VertexCount];
        DegreeSpan(graph, result);
        return result;
    }

    internal static void DegreeSpan(MathBlockGraph graph, Span<float> output)
    {
        output.Clear();
        foreach (var edge in graph)
        {
            output[edge.From]++;
            output[edge.To]++;
        }
    }
}
