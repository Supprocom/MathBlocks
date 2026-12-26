namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class CooperativeShapleyValuesV1Block
    {
        internal const string Identity = "cooperative.shapley-values@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateShapley();
        private static MathBlockType ShapleyType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
            return MathBlockType.Vector(types[0].Unit);
        }

        private static MathBlockOperation CreateShapley() => MathBlockOperationFactory.CreateDomain("cooperative.shapley-values", 1, ShapleyType, (inputs, domain) => MathBlockSpanKernels.EvaluateValue("cooperative.shapley-values@1", ShapleyType, inputs, domain.Options), [MathBlockValue.Vector([0f, 1f, 2f, 4f])], MathBlockValue.Vector([1.5f, 2.5f]), performanceIterations: 4);
    }
}
