namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphWeightedDegreeV1 = new(
        "graph.weighted-degree@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 15,
        () => CreateVector("graph.weighted-degree", path, [1f, 3f, 2f], WeightedGraphVector));
}
