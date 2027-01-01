namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphConnectedComponentCountV1 = new(
        "graph.connected-component-count@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 2,
        () => CreateScalar("graph.connected-component-count", graph => MathBlockGraphMath.ConnectedComponentCount(graph), path, 1f, DimensionlessGraphScalar));
}
