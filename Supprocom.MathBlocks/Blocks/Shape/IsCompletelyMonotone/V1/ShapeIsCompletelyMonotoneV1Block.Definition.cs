namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ShapeIsCompletelyMonotoneV1 = new(
        "shape.is-completely-monotone@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 14,
        () => CreateVectorBoolean("shape.is-completely-monotone", MathBlockAdvanced.IsCompletelyMonotone, MathBlockValue.Vector([1f, 0.5f, 0.25f]), true));
}
