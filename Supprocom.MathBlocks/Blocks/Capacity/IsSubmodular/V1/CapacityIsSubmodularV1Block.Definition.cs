namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature CapacityIsSubmodularV1 = new(
        "capacity.is-submodular@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 1,
        () => CreateSetFunctionBoolean("capacity.is-submodular", MathBlockAdvanced.IsSubmodular, true));
    private static MathBlockOperation CreateSetFunctionBoolean(string identifier, Func<IReadOnlyList<float>, bool> function, bool expected) => MathBlockOperationFactory.CreateDomain(identifier, 1, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        return MathBlockType.Boolean;
    }, (inputs, domain) => IsPowerOfTwo(inputs[0].AsVector().Count) && inputs[0].AsVector().Count <= domain.Options.MaximumSubmodularSetFunctionValues ? MathBlockValue.Boolean(function(inputs[0].AsVector())) : MathBlockValue.Invalid(MathBlockType.Boolean, "The set-function length is invalid."), [MathBlockValue.Vector([0f, 0.4f, 0.6f, 1f])], MathBlockValue.Boolean(expected), performanceIterations: 2);
}
