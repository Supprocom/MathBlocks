namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature GeometryFisherRaoDistanceV1 = new(
        "geometry.fisher-rao-distance@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Geometry, 9,
        () => CreatePositiveVectorMetric("geometry.fisher-rao-distance", MathBlockAdvanced.FisherRaoDistance, MathBlockValue.Vector([0.5f, 0.5f]), MathBlockValue.Vector([1f, 0f]), Math.PI / 2f, distribution: true));
}
