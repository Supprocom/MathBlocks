namespace Supprocom.MathBlocks;

public static partial class MathBlockGeometry
{
    /// <summary>Computes the <c>geometry.circumradius@1</c> mathematical operation.</summary>
    public static float Circumradius(MathBlockPoint first, MathBlockPoint second, MathBlockPoint third)
    {
        // The three edges share one scale: their lengths and the cross product of two of them then stay in range together.
        var oppositeFirst = new MathBlockPoint(second.X - third.X, second.Y - third.Y);
        var toSecond = new MathBlockPoint(second.X - first.X, second.Y - first.Y);
        var toThird = new MathBlockPoint(third.X - first.X, third.Y - first.Y);
        var largest = 0f;
        foreach (ref readonly var edge in (ReadOnlySpan<MathBlockPoint>)[oppositeFirst, toSecond, toThird])
            largest = MathBlockSquareScale.Larger(MathBlockSquareScale.Larger(largest, edge.X), edge.Y);
        var scale = MathBlockSquareScale.Of(largest);
        oppositeFirst = new MathBlockPoint(oppositeFirst.X * scale, oppositeFirst.Y * scale);
        toSecond = new MathBlockPoint(toSecond.X * scale, toSecond.Y * scale);
        toThird = new MathBlockPoint(toThird.X * scale, toThird.Y * scale);
        var firstLength = Math.Sqrt(oppositeFirst.X * oppositeFirst.X + oppositeFirst.Y * oppositeFirst.Y);
        var secondLength = Math.Sqrt(toThird.X * toThird.X + toThird.Y * toThird.Y);
        var thirdLength = Math.Sqrt(toSecond.X * toSecond.X + toSecond.Y * toSecond.Y);
        return firstLength * secondLength * thirdLength / (2f * Math.Abs(Cross(default, toSecond, toThird))) / scale;
    }
}
