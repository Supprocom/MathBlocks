namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryDiameterV1 = new(
        "geometry.diameter@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 6,
        () => CreatePointSetScalar("geometry.diameter", MathBlockGeometry.Diameter, MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(3f, 4f)])), 5f, LengthType));
}
