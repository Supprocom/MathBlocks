namespace Supprocom.MathBlocks;

// A per-thread float buffer the window kernels reuse across rows (and runs) instead of allocating on each row.
// The kernels are shared between threads, so the buffer is thread-local; a row writes it before it reads it.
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
}
