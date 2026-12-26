namespace Supprocom.MathBlocks;

// Per-thread work arrays of the window kernels, reused across rows, widths and runs instead of allocating on each call.
// A kernel instance can run on several threads, so every array is thread-static; each buffer grows monotonically and
// callers slice to the active width so switching between window widths allocates nothing.
internal static class MathBlockWindowScratch
{
    [ThreadStatic]
    private static float[]? products;

    [ThreadStatic]
    private static float[]? sorted;

    [ThreadStatic]
    private static float[]? logarithms;

    [ThreadStatic]
    private static float[]? pairs;

    [ThreadStatic]
    private static float[]? pairWork;

    [ThreadStatic]
    private static int[]? selectionDeque;

    [ThreadStatic]
    private static float[]? orderValues;

    [ThreadStatic]
    private static float[]? orderWork;

    [ThreadStatic]
    private static float[]? orderDeviations;

    // The products buffer of Dot(p, p): at least length elements; contents are unspecified.
    internal static Span<float> Products(int length) => Grow(ref products, length);

    // Pairwise averages or slopes buffer: at least length elements.
    internal static Span<float> Pairs(int length) => Grow(ref pairs, length);

    // Merge-sort work buffer for pairwise values: at least length elements.
    internal static Span<float> PairWork(int length) => Grow(ref pairWork, length);

    // The sorted copy of a window: sliced to exactly length elements.
    internal static Span<float> Sorted(int length) => Grow(ref sorted, length)[..length];

    // The per-element natural logarithms buffer (or 2 * width mirrored ring): sliced to exactly length elements.
    internal static Span<float> Logarithms(int length) => Grow(ref logarithms, length)[..length];

    // Monotone deque index ring of capacity at least length.
    internal static int[] SelectionDeque(int length) => GrowIntArray(ref selectionDeque, length);

    // Scratch copy of values for order-statistic selection and sorting: sliced to exactly length elements.
    internal static Span<float> OrderValues(int length) => Grow(ref orderValues, length)[..length];

    // Fallback merge-sort scratch for order-statistic routines: sliced to exactly length elements.
    internal static Span<float> OrderWork(int length) => Grow(ref orderWork, length)[..length];

    // Separate deviations buffer for non-finite median absolute deviation fallback: sliced to exactly length elements.
    internal static Span<float> OrderDeviations(int length) => Grow(ref orderDeviations, length)[..length];

    private static Span<float> Grow(ref float[]? slot, int length) => GrowArray(ref slot, length);

    private static float[] GrowArray(ref float[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new float[length];
        return slot;
    }

    private static int[] GrowIntArray(ref int[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new int[length];
        return slot;
    }
}
