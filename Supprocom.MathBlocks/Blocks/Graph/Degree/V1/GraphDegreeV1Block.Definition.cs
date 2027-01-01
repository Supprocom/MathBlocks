namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphDegreeV1 = new(
        "graph.degree@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 3,
        () => CreateVector("graph.degree", path, [1f, 2f, 1f], DimensionlessGraphVector));
}
