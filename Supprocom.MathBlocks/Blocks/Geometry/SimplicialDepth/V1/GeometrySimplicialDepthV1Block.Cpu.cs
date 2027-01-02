
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>geometry.simplicial-depth@1</c> mathematical operation.</summary>
    public static float SimplicialDepth(IReadOnlyList<MathBlockPoint> sample, MathBlockPoint point)
    {
        ArgumentNullException.ThrowIfNull(sample);
        var containing = 0;
        var total = 0;
        for (var first = 0; first < sample.Count; first++)
        {
            for (var second = first + 1; second < sample.Count; second++)
            {
                for (var third = second + 1; third < sample.Count; third++)
                {
                    total++;
                    // A degenerate triangle holds no point. For any other triangle a coordinate that is not finite (an overflowing
                    // denominator or numerator) makes the depth not finite (invalid); a NaN would fail both bounds and count as outside.
                    if (MathBlockGeometry.BarycentricDenominator(sample[first], sample[second], sample[third]) == 0f)
                        continue;
                    var coordinates = MathBlockGeometry.BarycentricCoordinates(point, sample[first], sample[second], sample[third]);
                    if (!MathBlockCollectionPrimitives.All(coordinates, Math.IsFinite))
                        return Math.NaN;
                    if (MathBlockCollectionPrimitives.All(coordinates, value => value >= 0f && value <= MathBlockPrimitives.WholeShare))
                        containing++;
                }
            }
        }

        return (float)containing / total;
    }
}
