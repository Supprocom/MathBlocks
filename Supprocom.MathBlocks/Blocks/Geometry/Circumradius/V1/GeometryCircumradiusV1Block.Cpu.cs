namespace Supprocom.MathBlocks;

internal static partial class MathBlockGeometry
{
    /// <summary>Computes the <c>geometry.circumradius@1</c> mathematical operation.</summary>
    public static float Circumradius(MathBlockPoint first, MathBlockPoint second, MathBlockPoint third)
    {
        // The three edges share one scale: the product of their lengths and the cross product of two of them then stay in range
        // together. Each length has a scale of its own besides, for an edge far shorter than the others.
        var oppositeFirst = new MathBlockPoint(second.X - third.X, second.Y - third.Y);
        var toSecond = new MathBlockPoint(second.X - first.X, second.Y - first.Y);
        var toThird = new MathBlockPoint(third.X - first.X, third.Y - first.Y);
        var largest = 0f;
        foreach (ref readonly var edge in (ReadOnlySpan<MathBlockPoint>)[oppositeFirst, toSecond, toThird])
            largest = MathBlockSquareScale.Larger(MathBlockSquareScale.Larger(largest, edge.X), edge.Y);
        var scale = MathBlockScale.Of(largest);
        oppositeFirst = new MathBlockPoint(oppositeFirst.X * scale, oppositeFirst.Y * scale);
        toSecond = new MathBlockPoint(toSecond.X * scale, toSecond.Y * scale);
        toThird = new MathBlockPoint(toThird.X * scale, toThird.Y * scale);
        var firstLength = Distance(oppositeFirst, default);
        var secondLength = Distance(toThird, default);
        var thirdLength = Distance(toSecond, default);
        return firstLength * secondLength * thirdLength / (2f * Math.Abs(Cross(default, toSecond, toThird))) / scale;
    }
}
