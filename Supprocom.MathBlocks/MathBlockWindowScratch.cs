namespace Supprocom.MathBlocks;

// Per-thread work arrays of the window kernels, reused across rows and runs instead of allocating on each row.
// A kernel instance can run on several threads, so every array is thread-static; a row writes an array before it
// reads it.
internal static class MathBlockWindowScratch
{
    [ThreadStatic]
    private static float[]? buffer;

    // A span of at least length elements; contents are unspecified.
    internal static Span<float> Get(int length)
    {
        if (buffer is null || buffer.Length < length)
            buffer = new float[length];
        return buffer;
    }

    // The slot's array when it has exactly length elements, otherwise a new one stored in the slot.
    internal static float[] Exact(ref float[]? slot, int length)
    {
        if (slot is null || slot.Length != length)
            slot = new float[length];
        return slot;
    }
}
