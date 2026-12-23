using System.Runtime.CompilerServices;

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
    private static float[]? sortWork;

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

    [ThreadStatic]
    private static float[]? heapRingValues;

    [ThreadStatic]
    private static int[]? selectionDeque;

    [ThreadStatic]
    private static int[]? heapLower;

    [ThreadStatic]
    private static int[]? heapUpper;

    [ThreadStatic]
    private static int[]? heapPositions;

    [ThreadStatic]
    private static int[]? heapSides;

    [ThreadStatic]
    private static int[]? heapRingRows;

    // The products buffer of Dot(p, p): at least length elements; contents are unspecified.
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
    internal static Span<int> Indices(int length) => GrowIntArray(ref indices, length);

    // Merge-sort work buffer for index permutations: at least length elements.
    internal static Span<int> IndexWork(int length) => GrowIntArray(ref indexWork, length);

    // The sorted copy of a window: sliced to exactly length elements.
    internal static Span<float> Sorted(int length) => Grow(ref sorted, length)[..length];

    // The merge-sort work span of SortInto: sliced to exactly length elements.
    internal static Span<float> SortWork(int length) => Grow(ref sortWork, length)[..length];

    // The per-element natural logarithms buffer (or 2 * width mirrored ring): sliced to exactly length elements.
    internal static Span<float> Logarithms(int length) => Grow(ref logarithms, length)[..length];

    // Sliding quantile ring of live window values indexed by slot 0 .. width - 1.
    internal static float[] HeapRingValues(int length) => GrowArray(ref heapRingValues, length);

    // Monotone deque index ring of capacity at least length.
    internal static int[] SelectionDeque(int length) => GrowIntArray(ref selectionDeque, length);

    // Sliding quantile lower max-heap of capacity at least length.
    internal static int[] HeapLower(int length) => GrowIntArray(ref heapLower, length);

    // Sliding quantile upper min-heap of capacity at least length.
    internal static int[] HeapUpper(int length) => GrowIntArray(ref heapUpper, length);

    // Sliding quantile slot-to-heap-position map of capacity at least length.
    internal static int[] HeapPositions(int length) => GrowIntArray(ref heapPositions, length);

    // Sliding quantile slot-to-heap-side map of capacity at least length.
    internal static int[] HeapSides(int length) => GrowIntArray(ref heapSides, length);

    // Sliding quantile ring of live row indexes indexed by slot 0 .. width - 1.
    internal static int[] HeapRingRows(int length) => GrowIntArray(ref heapRingRows, length);

    // Updates an index-stable ascending sorted window of length >= 1 by removing the oldest window element (lowest
    // series index among equal values, hence LowerBound) and inserting the newest window element (highest series index
    // among equal values, hence UpperBound), preserving exact StableMergeSort order including -0.0f and +0.0f ties.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void SlideSorted(Span<float> windowSorted, float outgoing, float incoming)
    {
        if (windowSorted.Length <= MathBlockSampleSizes.Single)
        {
            windowSorted[0] = incoming;
            return;
        }

        var low = 0;
        var high = windowSorted.Length;
        while (low < high)
        {
            var middle = (low + high) >>> 1;
            if (windowSorted[middle] < outgoing)
                low = middle + 1;
            else
                high = middle;
        }

        var removeIndex = low;
        low = 0;
        high = windowSorted.Length;
        while (low < high)
        {
            var middle = (low + high) >>> 1;
            if (incoming < windowSorted[middle])
                high = middle;
            else
                low = middle + 1;
        }

        var insertUpper = low;
        if (insertUpper <= removeIndex)
        {
            if (insertUpper < removeIndex)
                windowSorted.Slice(insertUpper, removeIndex - insertUpper).CopyTo(windowSorted[(insertUpper + 1)..]);
            windowSorted[insertUpper] = incoming;
            return;
        }

        var target = insertUpper - 1;
        if (target > removeIndex)
            windowSorted.Slice(removeIndex + 1, target - removeIndex).CopyTo(windowSorted[removeIndex..]);
        windowSorted[target] = incoming;
    }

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
