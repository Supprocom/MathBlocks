namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryHausdorffDistanceV1 = new(
        "geometry.hausdorff-distance@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 12,
        () => CreatePointPairScalar("geometry.hausdorff-distance", MathBlockGeometry.HausdorffDistance, MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(1f, 0f)])), MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 1f), new(1f, 1f)])), 1f));
}
