namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static class VectorGatherV1Block
    {
        internal const string Identity = "vector.gather@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.Forward;
        internal static MathBlockOperation Create() => CreateGather();
        private static MathBlockOperation CreateGather() => MathBlockOperationFactory.Create("vector.gather", 2, GatherType, inputs => MathBlockSpanKernels.EvaluateValue("vector.gather@1", GatherType, inputs, MathBlockDomainOptions.Default),
            [vector, MathBlockValue.Vector([3f, 1f])],
            MathBlockValue.Vector([4f, 2f]),
            performanceIterations: 16);

        private static MathBlockType GatherType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
            MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Vector);
            MathBlockTypeRules.RequireDimensionless(types[1]);
            return MathBlockType.Vector(types[0].Unit, types[1].Rows);
        }
    }
}
