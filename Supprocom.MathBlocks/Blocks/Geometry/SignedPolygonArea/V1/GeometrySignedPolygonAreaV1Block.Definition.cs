namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometrySignedPolygonAreaV1 = new(
        "geometry.signed-polygon-area@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 17,
        () => CreatePointSetScalar("geometry.signed-polygon-area", MathBlockGeometry.SignedPolygonArea, square, 1f, AreaType));
}
