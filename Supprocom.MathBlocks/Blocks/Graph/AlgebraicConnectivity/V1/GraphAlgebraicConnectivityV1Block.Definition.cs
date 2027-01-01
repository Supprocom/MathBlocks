namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphAlgebraicConnectivityV1 = new(
        "graph.algebraic-connectivity@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 0,
        () => CreateJacobiScalar("graph.algebraic-connectivity", MathBlockGraphMath.AlgebraicConnectivity, triangle, 3f, WeightedGraphScalar));
}
