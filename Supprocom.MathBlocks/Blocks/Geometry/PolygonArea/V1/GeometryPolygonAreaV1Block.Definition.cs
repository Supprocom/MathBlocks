namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryPolygonAreaV1 = new(
        "geometry.polygon-area@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 16,
        () => CreatePointSetScalar("geometry.polygon-area", MathBlockGeometry.PolygonArea, square, 1f, AreaType));
}
