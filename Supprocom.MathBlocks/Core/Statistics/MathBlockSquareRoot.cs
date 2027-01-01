namespace Supprocom.MathBlocks;

// The square root that MathBlockPairMoments takes on CoreCLR. The device translation takes Shared/MathBlockSquareRoot.cs in
// its place: the device's correctly rounded root, which a shared file cannot name.
internal static class MathBlockSquareRoot
{
    public static float Of(float value) => Math.Sqrt(value);
}

// Marks a pointer parameter that is only read. The device translation reads the CSharp2CUDA attribute of this name in its
// place (Shared/MathBlockSquareRoot.cs).
[AttributeUsage(AttributeTargets.Parameter)]
internal sealed class CudaReadOnlyAttribute : Attribute;
