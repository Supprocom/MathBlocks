namespace Supprocom.MathBlocks;

// The square root that MathBlockPairMoments takes on CoreCLR. The device translation takes Shared/MathBlockSquareRoot.cs in
// its place: the device's correctly rounded root, which a shared file cannot name.
internal static class MathBlockSquareRoot
{
    public static float Of(float value) => Math.Sqrt(value);
}
