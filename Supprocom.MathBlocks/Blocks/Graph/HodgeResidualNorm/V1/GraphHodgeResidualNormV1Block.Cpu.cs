namespace Supprocom.MathBlocks;

public static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.hodge-residual-norm@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float HodgeResidualNorm(MathBlockGraph graph, IReadOnlyList<float> potential)
    {
        ArgumentNullException.ThrowIfNull(graph);
        ArgumentNullException.ThrowIfNull(potential);
        MathBlockGuard.RequireCount(potential.Count, graph.VertexCount, nameof(potential));
        var sumSquares = 0f;
        foreach (var edge in graph)
        {
            var residual = potential[edge.To] - potential[edge.From] - edge.Weight;
            sumSquares += residual * residual;
        }

        return Math.Sqrt(sumSquares);
    }
}
