namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryDistanceV1 = new(
        "geometry.distance@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 8,
        () => CreatePointPairScalar("geometry.distance", (left, right) => MathBlockGeometry.Distance(left[0], right[0]), Singleton(0f, 0f), Singleton(3f, 4f), 5f));
}
