namespace Supprocom.MathBlocks;

public static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.hodge-residual-norm@1</c> mathematical operation. A potential without a value for a vertex of an edge is refused with an exception.</summary>
    public static float HodgeResidualNorm(MathBlockGraph graph, IReadOnlyList<float> potential)
    {
        ArgumentNullException.ThrowIfNull(graph);
        ArgumentNullException.ThrowIfNull(potential);
        var largest = 0f;
        foreach (var edge in graph)
            largest = MathBlockSquareScale.Larger(largest, potential[edge.To] - potential[edge.From] - edge.Weight);
        var scale = MathBlockSquareScale.Of(largest);
        var sumSquares = 0f;
        foreach (var edge in graph)
        {
            var residual = (potential[edge.To] - potential[edge.From] - edge.Weight) * scale;
            sumSquares += residual * residual;
        }

        return Math.Sqrt(sumSquares) / scale;
    }
}
