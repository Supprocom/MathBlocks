namespace Supprocom.MathBlocks;

internal static partial class TransportMathBlocks
{
    internal static class TransportCouplingCostV1Block
    {
        internal const string Identity = "transport.coupling-cost@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateCouplingCost();
        private static MathBlockOperation CreateCouplingCost() => MathBlockOperationFactory.Create("transport.coupling-cost", 2, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Matrix);
            MathBlockTypeRules.RequireCompatibleShape(types[0], types[1]);
            MathBlockTypeRules.RequireDimensionless(types[0]);
            return MathBlockType.Scalar(types[1].Unit);
        }, inputs => inputs[0].AsMatrix().Rows != inputs[1].AsMatrix().Rows || inputs[0].AsMatrix().Columns != inputs[1].AsMatrix().Columns ? MathBlockValue.Invalid(MathBlockType.Scalar(inputs[1].Type.Unit), "The coupling and the cost must have the same shape.") : MathBlockValue.Scalar(MathBlockTransport.CouplingCost(inputs[0].AsMatrix(), inputs[1].AsMatrix()), inputs[1].Type.Unit), [MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [0.5f, 0f, 0f, 0.5f])), MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [0f, 1f, 1f, 0f]))], MathBlockValue.Scalar(0f), performanceIterations: 8);
    }
}
