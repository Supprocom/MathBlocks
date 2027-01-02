namespace Supprocom.MathBlocks;

internal static partial class MathBlockGeometry
{
    /// <summary>Computes the <c>geometry.polygon-area@1</c> mathematical operation.</summary>
    public static float PolygonArea(IReadOnlyList<MathBlockPoint> polygon) => Math.Abs(SignedPolygonArea(polygon));
}
