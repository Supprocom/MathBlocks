namespace Supprocom.MathBlocks;

internal static partial class GraphMathBlocks
{
    internal static class GraphHodgePotentialV1Block
    {
        internal const string Identity = "graph.hodge-potential@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateHodgePotential();
        private static MathBlockOperation CreateHodgePotential() => MathBlockOperationFactory.Create("graph.hodge-potential", 1, WeightedGraphVector, inputs => MathBlockSpanKernels.EvaluateValue("graph.hodge-potential@1", WeightedGraphVector, inputs, MathBlockDomainOptions.Default), [MathBlockValue.Graph(new MathBlockGraph(3, [new(0, 1, 1f), new(1, 2, 2f)]))], MathBlockValue.Vector([0f, 1f, 3f]), performanceIterations: 4);
    }
}
