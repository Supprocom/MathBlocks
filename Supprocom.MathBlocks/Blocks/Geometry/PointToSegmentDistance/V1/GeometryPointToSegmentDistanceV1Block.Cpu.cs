namespace Supprocom.MathBlocks;

public static partial class MathBlockGeometry
{
    /// <summary>Computes the <c>geometry.point-to-segment-distance@1</c> mathematical operation.</summary>
    public static float PointToSegmentDistance(MathBlockPoint point, MathBlockPoint start, MathBlockPoint end)
    {
        var x = end.X - start.X;
        var y = end.Y - start.Y;
        var toX = point.X - start.X;
        var toY = point.Y - start.Y;
        // The projection is a ratio of products of differences: all four are scaled alike, and the foot uses the unscaled edge.
        var largest = MathBlockSquareScale.Larger(MathBlockSquareScale.Larger(0f, x), y);
        var scale = MathBlockSquareScale.Of(MathBlockSquareScale.Larger(MathBlockSquareScale.Larger(largest, toX), toY));
        var scaledX = x * scale;
        var scaledY = y * scale;
        var lengthSquare = scaledX * scaledX + scaledY * scaledY;
        if (lengthSquare == 0f)
            return Distance(point, start);
        var projection = (toX * scale * scaledX + toY * scale * scaledY) / lengthSquare;
        projection = Math.Clamp(projection, 0f, 1f);
        return Distance(point, new MathBlockPoint(start.X + projection * x, start.Y + projection * y));
    }
}
