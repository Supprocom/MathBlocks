namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature InequalityGiniCoefficientV1 = new(
        "inequality.gini-coefficient@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 6,
        () => CreateVectorScalar("inequality.gini-coefficient", MathBlockAdvanced.GiniCoefficient, MathBlockValue.Vector([1f, 3f]), 0.25f, DimensionlessScalar));
}
