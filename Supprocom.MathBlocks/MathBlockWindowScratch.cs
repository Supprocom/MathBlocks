namespace Supprocom.MathBlocks;

// Per-thread work arrays of the window kernels that need one, reused across rows and runs. A kernel instance can run
// on several threads, so the arrays live in thread-static slots the kernels pass by reference.
internal static class MathBlockWindowScratch
{
    // The slot's array when it has exactly length elements, otherwise a new one stored in the slot.
    internal static float[] Exact(ref float[]? slot, int length)
    {
        if (slot is null || slot.Length != length)
            slot = new float[length];
        return slot;
    }
}
