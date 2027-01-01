namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphMinimumSpanningForestV1 = new(
        "graph.minimum-spanning-forest@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 8,
        () => CreateMinimumSpanningForest());
    private static MathBlockOperation CreateMinimumSpanningForest() => MathBlockOperationFactory.Create("graph.minimum-spanning-forest", 1, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Graph);
        return types[0];
    }, inputs => MathBlockValue.Graph(MathBlockGraphMath.MinimumSpanningForest(inputs[0].AsGraph()), inputs[0].Type.Unit), [triangle], MathBlockValue.Graph(new MathBlockGraph(3, [new(0, 1, 1f), new(0, 2, 1f)])), performanceIterations: 4);
}
