namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static readonly MathBlockFeature VectorUniqueV1 = new(
        "vector.unique@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Vector, 49,
        () => CreateUnique());
    private static MathBlockType UniqueType(IReadOnlyList<MathBlockType> types)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        return MathBlockType.Vector(types[0].Unit);
    }

    private static MathBlockOperation CreateUnique() => MathBlockOperationFactory.CreateKernel("vector.unique", 1, UniqueType, [MathBlockValue.Vector([1f, 2f, 1f])], MathBlockValue.Vector([1f, 2f]), performanceIterations: 16);
}
