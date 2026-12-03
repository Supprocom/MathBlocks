namespace Supprocom.MathBlocks;

// Per-thread work arrays of the window kernels, reused across rows and runs instead of allocating on each row.
// A kernel instance can run on several threads, so every array is thread-static; a row writes an array before it
// reads it, and no kernel holds one across a call into another kernel.
internal static class MathBlockWindowScratch
{
    [ThreadStatic]
    private static float[]? products;

    [ThreadStatic]
    private static float[]? sorted;

    [ThreadStatic]
    private static float[]? sortWork;

    [ThreadStatic]
    private static float[]? deviations;

    [ThreadStatic]
    private static float[]? logarithms;

    // The products buffer of Dot(p, p): at least length elements (it only grows); contents are unspecified.
    internal static Span<float> Products(int length)
    {
        if (products is null || products.Length < length)
            products = new float[length];
        return products;
    }

    // The sorted copy of a window: exactly length elements.
    internal static float[] Sorted(int length) => Exact(ref sorted, length);

    // The merge-sort work array of SortInto: exactly length elements.
    internal static float[] SortWork(int length) => Exact(ref sortWork, length);

    // The absolute deviations of the median absolute deviation: exactly length elements.
    internal static float[] Deviations(int length) => Exact(ref deviations, length);

    // The per-element natural logarithms of the geometric mean: exactly length elements.
    internal static float[] Logarithms(int length) => Exact(ref logarithms, length);

    // The slot's array when it has exactly length elements, otherwise a new one stored in the slot.
    private static float[] Exact(ref float[]? slot, int length)
    {
        if (slot is null || slot.Length != length)
            slot = new float[length];
        return slot;
    }
}
