namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static class GraphFromDirectedAdjacencyV1Block
    {
        internal const string Identity = "graph.from-directed-adjacency@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateGraphFromAdjacency();
        private static MathBlockOperation CreateGraphFromAdjacency() => MathBlockOperationFactory.Create("graph.from-directed-adjacency", 1, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            if (types[0].Rows != 0 && types[0].Columns != 0 && types[0].Rows != types[0].Columns)
                throw new InvalidOperationException("The adjacency matrix must be square.");
            return MathBlockType.Graph(types[0].Unit, types[0].Rows);
        }, inputs => !MathBlockGuard.IsSquare(inputs[0].AsMatrix()) ? MathBlockValue.Invalid(MathBlockType.Graph(inputs[0].Type.Unit, inputs[0].Type.Rows), "The adjacency matrix must be square.") : MathBlockValue.Graph(MathBlockStructure.DirectedGraphFromAdjacency(inputs[0].AsMatrix()), inputs[0].Type.Unit), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [0f, 2f, 0f, 0f]))], MathBlockValue.Graph(new MathBlockGraph(2, [new(0, 1, 2f)])), performanceIterations: 16);
    }
}
