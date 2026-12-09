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

    [ThreadStatic]
    private static float[]? pairs;

    [ThreadStatic]
    private static float[]? pairWork;

    [ThreadStatic]
    private static float[]? leftScratch;

    [ThreadStatic]
    private static float[]? rightScratch;

    [ThreadStatic]
    private static int[]? indices;

    [ThreadStatic]
    private static int[]? indexWork;

    // The products buffer of Dot(p, p): at least length elements (it only grows); contents are unspecified.
    internal static Span<float> Products(int length) => Grow(ref products, length);

    // Pairwise averages or slopes buffer: at least length elements.
    internal static Span<float> Pairs(int length) => Grow(ref pairs, length);

    // Merge-sort work buffer for pairwise values: at least length elements.
    internal static Span<float> PairWork(int length) => Grow(ref pairWork, length);

    // Left series work buffer (ranks or row distance means): at least length elements.
    internal static Span<float> LeftScratch(int length) => Grow(ref leftScratch, length);

    // Right series work buffer (ranks or row distance means): at least length elements.
    internal static Span<float> RightScratch(int length) => Grow(ref rightScratch, length);

    // Index permutation buffer: at least length elements.
    internal static Span<int> Indices(int length) => GrowInt(ref indices, length);

    // Merge-sort work buffer for index permutations: at least length elements.
    internal static Span<int> IndexWork(int length) => GrowInt(ref indexWork, length);

    private static Span<int> GrowInt(ref int[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new int[length];
        return slot;
    }

    private static Span<float> Grow(ref float[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new float[length];
        return slot;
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
