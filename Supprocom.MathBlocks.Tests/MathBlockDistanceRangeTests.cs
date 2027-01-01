using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Distances whose squared differences leave the float range.</summary>
[Collection("CudaCard")]
public sealed class MathBlockDistanceRangeTests
{
    private static readonly int[] Powers = [-100, -60, -40, 40, 60, 100];

    // Point, segment start, segment end; also the three corners of a triangle and two short paths.
    private static readonly MathBlockPoint[] Ordinary = [new(0.3f, 7f), new(-1.25f, 0.7f), new(3f, -0.25f)];
    private static readonly MathBlockPoint[] Other = [new(2f, 5.5f), new(-3f, -1f), new(0.5f, 0.25f)];

    // Triangles with one edge far shorter than the other two, whose square underflows in the scale of the long ones, and their circumradii.
    private static readonly (MathBlockPoint[] Corners, double Radius)[] ShortEdges =
    [
        ([new(-2.6270507e-19f, -4.822358e-23f), new(1.1782897e-19f, -1.416307e-21f), new(-2.5176116e-20f, -1.225061e12f)], 6.125345e11),
        ([new(0f, 0f), new(1e-18f, 0f), new(0f, 2e12f)], 1e12),
        ([new(0f, 3e14f), new(0f, 0f), new(5e-16f, 0f)], 1.5e14)
    ];

    private static MathBlockPoint Scale(MathBlockPoint point, int k) => new(MathF.ScaleB(point.X, k), MathF.ScaleB(point.Y, k));

    private static MathBlockPoint[] Scale(MathBlockPoint[] points, int k) => [.. points.Select(point => Scale(point, k))];

    private static MathBlockValue Points(params MathBlockPoint[] points) => MathBlockValue.PointSet(new MathBlockPointSet(points));

    /// <summary>Verifies distances, segment distances and circumradii whose squares or products leave the range.</summary>
    [Fact]
    public void SmallAndLargeShapesKeepTheirSizes()
    {
        foreach (var k in (int[])[-80, -60, 50, 70])
        {
            var unit = MathF.ScaleB(1f, k);
            AssertBits(5f * unit, MathBlockGeometry.Distance(new(0f, 0f), new(3f * unit, 4f * unit)));
            AssertBits(3f * unit, MathBlockGeometry.PointToSegmentDistance(new(0f, 3f * unit), new(-4f * unit, 0f), new(4f * unit, 0f)));
            AssertBits(2.5f * unit, MathBlockGeometry.Circumradius(new(0f, 0f), new(3f * unit, 0f), new(0f, 4f * unit)));
        }
    }

    /// <summary>Verifies the circumradius of a triangle with one edge far shorter than the others.</summary>
    [Fact]
    public void ACircumradiusCountsAnEdgeFarShorterThanTheOthers()
    {
        foreach (var (corners, radius) in ShortEdges)
        {
            foreach (var (first, second, third) in new[] { (0, 1, 2), (1, 2, 0), (2, 0, 1), (2, 1, 0) })
            {
                var actual = MathBlockGeometry.Circumradius(corners[first], corners[second], corners[third]);
                Assert.InRange(actual / radius, 1.0 - 1e-6, 1.0 + 1e-6);
            }
        }
    }

    /// <summary>Verifies two points at an infinite distance from each other are at distance zero from themselves.</summary>
    [Fact]
    public void AnInfiniteDifferenceStaysInfinite()
    {
        MathBlockPoint[] points = [new(3e38f, 0f), new(-3e38f, 0f)];
        Assert.Equal(float.PositiveInfinity, MathBlockGeometry.Distance(points[0], points[1]));
        AssertBits(0f, MathBlockGeometry.HausdorffDistance(points, points));
        AssertBits(0f, MathBlockGeometry.DiscreteFrechetDistance(points, points));
    }

    /// <summary>Verifies f(shape * 2^k) == f(shape) * 2^k bit for bit.</summary>
    [Fact]
    public void ScalingTheShapeScalesTheResult()
    {
        foreach (var k in Powers)
        {
            var scaled = Scale(Ordinary, k);
            AssertBits(MathF.ScaleB(MathBlockGeometry.Distance(Ordinary[0], Ordinary[1]), k), MathBlockGeometry.Distance(scaled[0], scaled[1]));
            AssertBits(
                MathF.ScaleB(MathBlockGeometry.PointToSegmentDistance(Ordinary[0], Ordinary[1], Ordinary[2]), k),
                MathBlockGeometry.PointToSegmentDistance(scaled[0], scaled[1], scaled[2]));
            AssertBits(
                MathF.ScaleB(MathBlockGeometry.Circumradius(Ordinary[0], Ordinary[1], Ordinary[2]), k),
                MathBlockGeometry.Circumradius(scaled[0], scaled[1], scaled[2]));
            AssertBits(
                MathF.ScaleB(MathBlockGeometry.HausdorffDistance(Ordinary, Other), k),
                MathBlockGeometry.HausdorffDistance(scaled, Scale(Other, k)));
        }
    }

    /// <summary>Verifies ordinary shapes keep the bits of the plain formulas.</summary>
    [Fact]
    public void OrdinaryShapesKeepTheirBits()
    {
        var (point, start, end) = (Ordinary[0], Ordinary[1], Ordinary[2]);
        AssertBits(Length(point, start), MathBlockGeometry.Distance(point, start));
        var x = end.X - start.X;
        var y = end.Y - start.Y;
        var projection = Math.Clamp(((point.X - start.X) * x + (point.Y - start.Y) * y) / (x * x + y * y), 0f, 1f);
        AssertBits(
            Length(point, new(start.X + projection * x, start.Y + projection * y)),
            MathBlockGeometry.PointToSegmentDistance(point, start, end));
        var cross = (start.X - point.X) * (end.Y - point.Y) - (start.Y - point.Y) * (end.X - point.X);
        AssertBits(
            Length(start, end) * Length(point, end) * Length(point, start) / (2f * MathF.Abs(cross)),
            MathBlockGeometry.Circumradius(point, start, end));

        static float Length(MathBlockPoint left, MathBlockPoint right) =>
            MathF.Sqrt((left.X - right.X) * (left.X - right.X) + (left.Y - right.Y) * (left.Y - right.Y));
    }

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        foreach (var k in (int[])[-100, -60, 0, 60, 100])
        {
            var shape = Scale(Ordinary, k);
            var other = Scale(Other, k);
            AssertDevice("geometry.distance@1", Points(shape[0]), Points(shape[1]));
            AssertDevice("geometry.point-to-segment-distance@1", Points(shape[0]), Points(shape[1], shape[2]));
            AssertDevice("geometry.circumradius@1", Points(shape));
            AssertDevice("geometry.hausdorff-distance@1", Points(shape), Points(other));
            AssertDevice("geometry.discrete-frechet-distance@1", Points(shape), Points(other));
            AssertDevice("geometry.gabriel-graph@1", Points(shape));
        }

        foreach (var (corners, _) in ShortEdges)
            AssertDevice("geometry.circumradius@1", Points(corners));

        var far = Points(new(3e38f, 0f), new(-3e38f, 0f));
        AssertDevice("geometry.hausdorff-distance@1", far, far);
        AssertDevice("geometry.discrete-frechet-distance@1", far, far);
    }
}
