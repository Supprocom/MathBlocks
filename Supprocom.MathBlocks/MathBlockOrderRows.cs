using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The CPU rows of the order-statistic windows (window.vector.median and quantile, window.statistics.interquartile-range and
// median-absolute-deviation, sequence.rolling-median and rolling-quantile). The window ends are taken in groups: a group's
// values (its rows and the width - 1 before them) are sorted once by (value, position), and the window slides over the group as
// a set of ranks (MathBlockRankSet). The device does the same with the same core (MathBlockOrderStatistic).
internal static unsafe class MathBlockOrderRows
{
    private const int FewestGroupRows = 4096;
    private const int DigitBits = 11;
    private const int Digits = 1 << DigitBits;

    [ThreadStatic] private static ulong[]? keys;
    [ThreadStatic] private static ulong[]? spare;
    [ThreadStatic] private static int[]? rankOf;
    [ThreadStatic] private static float[]? sortedValues;
    [ThreadStatic] private static ulong[]? words;
    [ThreadStatic] private static int[]? counts;
    [ThreadStatic] private static int[]? histogram;

    // Rows width - 1 .. count - 1 of a window form: the value or fill, and whether the value is finite. Either span may be empty.
    internal static void Window(
        int kind,
        ReadOnlySpan<float> series,
        int count,
        int width,
        float probability,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        if (count >= width)
            Run(kind, series[..count], width, probability, false, fill, values, valid, width - 1);
    }

    // sequence.rolling-quantile: output[start] is the quantile of values[start .. start + width - 1].
    internal static void Rolling(ReadOnlySpan<float> series, int width, float probability, Span<float> output) =>
        Run(MathBlockOrderStatistic.Quantile, series, width, probability, true, 0.0f, output, default, 0);

    // The window that ends at end is written to values[end - width + 1 + offset]. rolling: the maximum (probability 1) of equal
    // values is the first of them, and a value that is not finite is written as it is; offset is then 0 and fill unused.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void Run(
        int kind,
        ReadOnlySpan<float> series,
        int width,
        float probability,
        bool rolling,
        float fill,
        Span<float> values,
        Span<bool> valid,
        int offset)
    {
        var rows = series.Length - width + 1;
        var groupRows = (int)Math.Min(rows, Math.Max(FewestGroupRows, 4L * width));
        var largest = groupRows + width - 1;
        var keyBuffer = Grown(ref keys, largest);
        var spareBuffer = Grown(ref spare, largest);
        var rankBuffer = Grown(ref rankOf, largest);
        var sortedBuffer = Grown(ref sortedValues, largest);
        var wordBuffer = Grown(ref words, MathBlockRankSet.WordCount(largest));
        var countBuffer = Grown(ref counts, MathBlockRankSet.CountLength(largest));
        var histogramBuffer = Grown(ref histogram, 3 * Digits);
        var firstMaximum = rolling && probability == 1.0f;

        var cursor = stackalloc int[MathBlockOrderStatistic.Cursors];
        fixed (int* rank = rankBuffer)
        fixed (float* sorted = sortedBuffer)
        fixed (ulong* word = wordBuffer)
        fixed (int* countsPointer = countBuffer)
        {
            for (var first = 0; first < rows; first += groupRows)
            {
                var size = Math.Min(groupRows, rows - first) + width - 1;
                Sort(series.Slice(first, size), keyBuffer, spareBuffer, histogramBuffer, rank, sorted);
                MathBlockRankSet.Clear(word, countsPointer, size);
                for (var position = 0; position < width - 1; position++)
                    MathBlockRankSet.Add(word, countsPointer, size, rank[position]);
                for (var position = width - 1; position < size; position++)
                {
                    MathBlockRankSet.Add(word, countsPointer, size, rank[position]);
                    if (position == width - 1)
                        MathBlockOrderStatistic.Start(kind, word, countsPointer, size, width, probability, cursor);
                    else
                        MathBlockOrderStatistic.Track(cursor, rank[position], 1);
                    var result = firstMaximum
                        ? FirstMaximum(word, countsPointer, size, sorted, width)
                        : MathBlockOrderStatistic.Value(kind, word, countsPointer, size, sorted, width, probability, cursor);
                    var row = first + position - (width - 1) + offset;
                    if (rolling)
                    {
                        values[row] = result;
                    }
                    else
                    {
                        var finite = float.IsFinite(result);
                        if (!values.IsEmpty)
                            values[row] = finite ? result : fill;
                        if (!valid.IsEmpty)
                            valid[row] = finite;
                    }
                    MathBlockRankSet.Remove(word, countsPointer, size, rank[position - width + 1]);
                    MathBlockOrderStatistic.Track(cursor, rank[position - width + 1], -1);
                }
            }
        }
    }

    private static float FirstMaximum(ulong* word, int* countsPointer, int size, float* sorted, int width)
    {
        var rank = MathBlockRankSet.Kth(word, countsPointer, size, width - 1);
        var value = sorted[rank];
        if (value != 0.0f)
            return value;
        var low = 0;
        var high = rank;
        while (low < high)
        {
            var middle = low + ((high - low) >> 1);
            if (sorted[middle] < 0.0f)
                low = middle + 1;
            else
                high = middle;
        }
        var earliest = MathBlockRankSet.CountBelow(word, countsPointer, size, low);
        return sorted[MathBlockRankSet.Kth(word, countsPointer, size, earliest)];
    }

    // The ranks of a group: a stable radix sort of the keys on their value part, so equal values keep their positions' order.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void Sort(ReadOnlySpan<float> group, ulong[] from, ulong[] to, int[] histogramBuffer, int* rank, float* sorted)
    {
        var size = group.Length;
        var digits = histogramBuffer.AsSpan(0, 3 * Digits);
        digits.Clear();
        for (var position = 0; position < size; position++)
        {
            var key = MathBlockOrderStatistic.Key(group[position], position);
            from[position] = key;
            digits[(int)(key >> 32) & (Digits - 1)]++;
            digits[Digits + ((int)(key >> (32 + DigitBits)) & (Digits - 1))]++;
            digits[(2 * Digits) + (int)(key >> (32 + (2 * DigitBits)))]++;
        }
        for (var pass = 0; pass < 3; pass++)
        {
            var places = digits.Slice(pass * Digits, Digits);
            var total = 0;
            for (var digit = 0; digit < Digits; digit++)
            {
                var here = places[digit];
                places[digit] = total;
                total += here;
            }
            var shift = 32 + (pass * DigitBits);
            for (var index = 0; index < size; index++)
            {
                var key = from[index];
                to[places[(int)(key >> shift) & (Digits - 1)]++] = key;
            }
            (from, to) = (to, from);
        }
        for (var index = 0; index < size; index++)
        {
            var position = (int)(uint)from[index];
            rank[position] = index;
            sorted[index] = group[position];
        }
    }

    private static T[] Grown<T>(ref T[]? buffer, int length)
    {
        if (buffer is null || buffer.Length < length)
            buffer = new T[length];
        return buffer;
    }
}
