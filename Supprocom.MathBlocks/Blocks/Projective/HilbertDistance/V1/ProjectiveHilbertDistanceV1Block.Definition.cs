namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ProjectiveHilbertDistanceV1 = new(
        "projective.hilbert-distance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 12,
        () => CreatePositiveVectorMetric("projective.hilbert-distance", MathBlockAdvanced.HilbertProjectiveDistance, MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([1f, 1f]), MathBlockScalar.NaturalLogarithm(2f), distribution: false));
}
