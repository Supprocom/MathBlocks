namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryPerimeterV1 = new(
        "geometry.perimeter@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 14,
        () => CreatePointSetScalar("geometry.perimeter", MathBlockGeometry.Perimeter, square, 4f, LengthType));
}
