namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature OrderMajorizesV1 = new(
        "order.majorizes@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 11,
        () => CreateVectorPairBoolean("order.majorizes", MathBlockAdvanced.Majorizes, MathBlockValue.Vector([3f, 1f]), MathBlockValue.Vector([2f, 2f]), true));
    private static MathBlockOperation CreateVectorPairBoolean(string identifier, Func<IReadOnlyList<float>, IReadOnlyList<float>, bool> function, MathBlockValue left, MathBlockValue right, bool expected) => MathBlockOperationFactory.Create(identifier, 2, types =>
    {
        MathBlockTypeRules.SameBinary(types, MathBlockValueKind.Vector);
        return MathBlockType.Boolean;
    }, inputs => inputs[0].AsVector().Count == inputs[1].AsVector().Count
        ? MathBlockValue.Boolean(function(inputs[0].AsVector(), inputs[1].AsVector()))
        : MathBlockValue.Invalid(MathBlockType.Boolean, "The inputs must have the same length."), [left, right], MathBlockValue.Boolean(expected), performanceIterations: 8);
}
