namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryDiscreteFrechetDistanceV1 = new(
        "geometry.discrete-frechet-distance@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 7,
        () => CreatePointPairScalar("geometry.discrete-frechet-distance", MathBlockGeometry.DiscreteFrechetDistance, MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(1f, 0f)])), MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 1f), new(1f, 1f)])), 1f));
}
