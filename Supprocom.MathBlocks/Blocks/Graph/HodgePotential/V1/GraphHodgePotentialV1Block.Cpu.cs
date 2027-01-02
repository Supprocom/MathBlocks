namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.hodge-potential@1</c> mathematical operation.</summary>
    public static bool TryHodgePotential(MathBlockGraph graph, out float[] potential)
    {
        ArgumentNullException.ThrowIfNull(graph);
        potential = new float[graph.VertexCount];
        if (graph.VertexCount == MathBlockSampleSizes.Single)
            return true;
        var reducedSize = graph.VertexCount - 1;
        var matrixValues = new float[reducedSize * reducedSize];
        var right = new float[reducedSize];
        foreach (var edge in graph)
        {
            if (edge.From != 0)
            {
                matrixValues[(edge.From - 1) * reducedSize + edge.From - 1] += 1f;
                right[edge.From - 1] -= edge.Weight;
            }

            if (edge.To != 0)
            {
                matrixValues[(edge.To - 1) * reducedSize + edge.To - 1] += 1f;
                right[edge.To - 1] += edge.Weight;
            }

            if (edge.From != 0 && edge.To != 0)
            {
                matrixValues[(edge.From - 1) * reducedSize + edge.To - 1] -= 1f;
                matrixValues[(edge.To - 1) * reducedSize + edge.From - 1] -= 1f;
            }
        }

        if (!MathBlockLinearAlgebra.TrySolve(new MathBlockMatrix(reducedSize, reducedSize, matrixValues, true), right, out var reduced))
            return false;
        for (var index = 0; index < reduced.Length; index++)
            potential[index + 1] = reduced[index];
        return true;
    }
}
