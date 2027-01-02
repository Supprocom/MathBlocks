namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Geometry contract.</summary>
internal static partial class MathBlockGeometry
{
    /// <summary>Computes the <c>geometry.barycentric-coordinates@1</c> mathematical operation.</summary>
    public static float[] BarycentricCoordinates(MathBlockPoint point, MathBlockPoint first, MathBlockPoint second, MathBlockPoint third)
    {
        var weights = new float[MathBlockSampleSizes.Triangle];
        BarycentricCoordinatesSpan(point, first, second, third, weights);
        return weights;
    }

    internal static void BarycentricCoordinatesSpan(MathBlockPoint point, MathBlockPoint first, MathBlockPoint second, MathBlockPoint third, Span<float> weights)
    {
        var denominator = BarycentricDenominator(first, second, third);
        // A denominator that overflows would divide the numerators by an infinity and give finite weights near zero.
        if (!Math.IsFinite(denominator))
        {
            weights.Fill(Math.NaN);
            return;
        }

        weights[0] = ((second.Y - third.Y) * (point.X - third.X) + (third.X - second.X) * (point.Y - third.Y)) / denominator;
        weights[1] = ((third.Y - first.Y) * (point.X - third.X) + (first.X - third.X) * (point.Y - third.Y)) / denominator;
        weights[2] = 1f - weights[0] - weights[1];
    }

    internal static float BarycentricDenominator(MathBlockPoint first, MathBlockPoint second, MathBlockPoint third) =>
        (second.Y - third.Y) * (first.X - third.X) + (third.X - second.X) * (first.Y - third.Y);
}
