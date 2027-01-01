namespace Supprocom.MathBlocks;

// The square root that MathBlockWindowAccurateSum takes on CoreCLR, correctly rounded. The device translation takes
// Shared/MathBlockWindowRoot.cs in its place.
internal static class MathBlockWindowRoot
{
    public static float Of(float value) => Math.Sqrt(value);
}
