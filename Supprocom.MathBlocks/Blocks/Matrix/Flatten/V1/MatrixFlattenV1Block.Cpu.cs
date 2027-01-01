namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static class MatrixFlattenV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateFlatten();
        private static MathBlockType FlattenType(IReadOnlyList<MathBlockType> types)
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            var length = types[0].Rows > 0 && types[0].Columns > 0 ? types[0].Rows * types[0].Columns : 0;
            return MathBlockType.Vector(types[0].Unit, length);
        }

        private static MathBlockOperation CreateFlatten() => MathBlockOperationFactory.CreateKernel("matrix.flatten", 1, FlattenType, [matrix], vector, performanceIterations: 32);
    }
}
