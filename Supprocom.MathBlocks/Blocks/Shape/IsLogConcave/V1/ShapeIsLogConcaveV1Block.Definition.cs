namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ShapeIsLogConcaveV1 = new(
        "shape.is-log-concave@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 15,
        () => CreateVectorBoolean("shape.is-log-concave", MathBlockAdvanced.IsLogConcave, MathBlockValue.Vector([1f, 2f, 1f]), true));
}
