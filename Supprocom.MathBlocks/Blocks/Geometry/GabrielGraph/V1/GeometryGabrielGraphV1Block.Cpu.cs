
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>geometry.gabriel-graph@1</c> mathematical operation.</summary>
    public static MathBlockGraph GabrielGraph(IReadOnlyList<MathBlockPoint> points)
    {
        ArgumentNullException.ThrowIfNull(points);
        return new MathBlockGraph(points.Count, GabrielEdges(points));
    }

    // The Gabriel edges before graph validation, whose weights are not finite when a distance overflows.
    internal static List<MathBlockGraphEdge> GabrielEdges(IReadOnlyList<MathBlockPoint> points)
    {
        var edges = new List<MathBlockGraphEdge>();
        for (var left = 0; left < points.Count; left++)
        {
            for (var right = left + 1; right < points.Count; right++)
            {
                var center = new MathBlockPoint((points[left].X + points[right].X) / 2f, (points[left].Y + points[right].Y) / 2f);
                var radius = MathBlockGeometry.Distance(points[left], points[right]) / 2f;
                var empty = true;
                for (var index = 0; index < points.Count; index++)
                {
                    if (index != left && index != right && MathBlockGeometry.Distance(points[index], center) < radius)
                    {
                        empty = false;
                        break;
                    }
                }

                if (empty)
                    edges.Add(new MathBlockGraphEdge(left, right, 2f * radius));
            }
        }

        return edges;
    }
}
