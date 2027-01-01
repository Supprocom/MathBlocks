namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class BooleanVectorNotV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateBooleanVectorNot();
        private static MathBlockType BooleanVectorNotType(IReadOnlyList<MathBlockType> types) =>
            MathBlockTypeRules.Unary(types, MathBlockValueKind.BooleanVector);

        private static MathBlockOperation CreateBooleanVectorNot() => MathBlockOperationFactory.CreateKernel(
            "boolean-vector.not",
            1,
            BooleanVectorNotType,
            [MathBlockValue.BooleanVector([true, false])],
            MathBlockValue.BooleanVector([false, true]),
            performanceIterations: 64);
    }
}
