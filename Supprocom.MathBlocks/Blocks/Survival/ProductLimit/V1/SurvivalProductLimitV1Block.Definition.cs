namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class SurvivalProductLimitV1Block
    {
        internal const string Identity = "survival.product-limit@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Expanding;
        internal static MathBlockOperation Create() => CreateProductLimit();
        private static MathBlockOperation CreateProductLimit() => MathBlockOperationFactory.Create("survival.product-limit", 2, ProductLimitType, inputs => MathBlockSpanKernels.EvaluateValue("survival.product-limit@1", ProductLimitType, inputs, MathBlockDomainOptions.Default),
            [MathBlockValue.Vector([1f, 1f]), MathBlockValue.Vector([4f, 3f])],
            MathBlockValue.Vector([0.75f, 0.5f]),
            performanceIterations: 8);

        private static MathBlockType ProductLimitType(IReadOnlyList<MathBlockType> types)
        {
            var vectors = MathBlockTypeRules.SameBinary(types, MathBlockValueKind.Vector);
            return MathBlockType.Vector(length: vectors.Rows);
        }
    }
}
