namespace Supprocom.MathBlocks;

// Window sources have no artificial arithmetic width cap; only memory and scratch limits apply.
internal static class MathBlockWindowWidth
{
    // The largest width of the window source with this number of MathBlockWindowSource; int.MaxValue because no source
    // has an artificial arithmetic cutoff.
    public static int Largest(int _) => int.MaxValue;
}
