namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static class CombinatoricsNonemptySubsetSumsV1Block
    {
        internal const string Identity = "combinatorics.nonempty-subset-sums@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.WholeSeries;
        internal static MathBlockOperation Create() => CreateSubsetSums();
        private static MathBlockType SubsetSumsType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
            return MathBlockType.Vector(types[0].Unit);
        }

        private static MathBlockOperation CreateSubsetSums() => MathBlockOperationFactory.CreateDomain("combinatorics.nonempty-subset-sums", 1, SubsetSumsType, (inputs, domain) => MathBlockSpanKernels.EvaluateValue("combinatorics.nonempty-subset-sums@1", SubsetSumsType, inputs, domain.Options), [MathBlockValue.Vector([1f, 2f])], MathBlockValue.Vector([1f, 2f, 3f]), performanceIterations: 4);
    }
}
