namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature InequalityLorenzCurveV1 = new(
        "inequality.lorenz-curve@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 7,
        () => CreateVectorUnary("inequality.lorenz-curve", MathBlockValue.Vector([1f, 3f]), [0f, 0.25f, 1f], DimensionlessVectorOutput));
}
