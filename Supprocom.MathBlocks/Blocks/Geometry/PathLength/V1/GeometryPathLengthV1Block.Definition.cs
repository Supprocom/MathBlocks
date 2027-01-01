namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryPathLengthV1 = new(
        "geometry.path-length@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 13,
        () => CreatePointSetScalar("geometry.path-length", MathBlockGeometry.PathLength, MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(3f, 4f)])), 5f, LengthType));
}
