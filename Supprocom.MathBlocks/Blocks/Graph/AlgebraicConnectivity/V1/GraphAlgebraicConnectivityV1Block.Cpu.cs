namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Graph Math contract.</summary>
public static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.algebraic-connectivity@1</c> mathematical operation.</summary>
    public static float AlgebraicConnectivity(MathBlockGraph graph) => AlgebraicConnectivity(graph, MathBlockDomainContext.Default) ?? float.NaN;

    // The second eigenvalue of the Laplacian under the context's Jacobi options, or null under the Invalid policy when Jacobi
    // stopped at its budget.
    internal static float? AlgebraicConnectivity(MathBlockGraph graph, MathBlockDomainContext domain)
    {
        ArgumentNullException.ThrowIfNull(graph);
        if (graph.VertexCount <= MathBlockSampleSizes.Single)
            return 0f;
        // The scale is chosen from the weights, before the Laplacian sums them: a sum of weights of 2^60 and more can overflow.
        var largest = 0f;
        foreach (var edge in graph)
        {
            var magnitude = Math.Abs(edge.Weight);
            if (magnitude > largest || float.IsNaN(magnitude))
                largest = magnitude;
        }
        var scale = MathBlockLinearAlgebra.PowerOfTwoScale(largest, MathBlockLinearAlgebra.SymmetricScaleLimit);
        return MathBlockLinearAlgebra.SymmetricEigenvalues(UndirectedLaplacian(graph, scale), domain)?[1] / scale;
    }
}
