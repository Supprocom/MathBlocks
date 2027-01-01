namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static readonly MathBlockFeature GraphUndirectedShortestPathsV1 = new(
        "graph.undirected-shortest-paths@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Graph, 14,
        () => CreateShortestPaths());
    private static MathBlockType ShortestPathsType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Graph);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(types[1]);
        return MathBlockType.Vector(types[0].Unit, types[0].Rows);
    }

    private static MathBlockOperation CreateShortestPaths() => MathBlockOperationFactory.Create("graph.undirected-shortest-paths", 2, ShortestPathsType, inputs => MathBlockSpanKernels.EvaluateValue("graph.undirected-shortest-paths@1", ShortestPathsType, inputs, MathBlockDomainOptions.Default), [path, MathBlockValue.Scalar(0f)], MathBlockValue.Vector([0f, 1f, 3f]), performanceIterations: 4);
}
