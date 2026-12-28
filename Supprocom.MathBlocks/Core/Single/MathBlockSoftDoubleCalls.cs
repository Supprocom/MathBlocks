namespace Supprocom.MathBlocks;

// Host-side forwarding wrapper so MathBlockSingleElementary can call MathBlockSoftDouble on CoreCLR
// while the Scalar CUDA unit links to Shared/MathBlockSoftDoubleExternals.cs without colliding with Window.
internal static class MathBlockSoftDoubleCalls
{
    public static ulong FromSingle(uint bits) => MathBlockSoftDouble.FromSingle(bits);

    public static ulong Mul(ulong left, ulong right) => MathBlockSoftDouble.Mul(left, right);

    public static ulong Div(ulong left, ulong right) => MathBlockSoftDouble.Div(left, right);

    public static uint ToSingle(ulong value) => MathBlockSoftDouble.ToSingle(value);
}
