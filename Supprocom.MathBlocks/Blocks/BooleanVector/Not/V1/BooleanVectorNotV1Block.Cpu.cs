namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class BooleanVectorNotV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateBooleanVectorNot();
        private static MathBlockType BooleanVectorNotType(IReadOnlyList<MathBlockType> types) =>
            MathBlockTypeRules.Unary(types, MathBlockValueKind.BooleanVector);

        private static MathBlockOperation CreateBooleanVectorNot() => MathBlockOperationFactory.Create(
            "boolean-vector.not",
            1,
            BooleanVectorNotType,
            inputs => MathBlockSpanKernels.EvaluateValue("boolean-vector.not@1", BooleanVectorNotType, inputs, MathBlockDomainOptions.Default),
            [MathBlockValue.BooleanVector([true, false])],
            MathBlockValue.BooleanVector([false, true]),
            performanceIterations: 64);
    }
}
