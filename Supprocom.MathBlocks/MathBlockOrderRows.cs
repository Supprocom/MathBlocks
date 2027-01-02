using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The CPU rows of the order-statistic windows (window.vector.median and quantile, window.statistics.interquartile-range,
// median-absolute-deviation and pseudomedian, window.vector.rank, sequence.rolling-median and rolling-quantile). The window ends are taken in groups: a group's
// values (its rows and the width - 1 before them) are sorted once by (value, position), and the window slides over the group as
// a set of ranks (MathBlockRankSet). The device does the same with the same core (MathBlockOrderStatistic). The masked forms
// (window-masked.*) are the same rows with a presence series: only present values enter the set, so the number of members
// changes from row to row and the order statistics are taken over it. Without a presence series every value is present.
internal static unsafe class MathBlockOrderRows
{
    internal const int FewestGroupRows = 4096;
    private const int KeyBits = sizeof(uint) * 8;
    // UGG override: UGG7001
    // Why: radix-sort digit width that splits a 32-bit float order key into three passes (3 * 11 >= 32).
    private const int DigitBits = 11;
    private const int Digits = MathBlockSampleSizes.Single << DigitBits;
    private const int PassCount = (KeyBits + DigitBits - MathBlockSampleSizes.Single) / DigitBits;
    // The counters Sort takes: one array of buckets for each of its passes.
    internal const int HistogramLength = PassCount * Digits;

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
            Run(kind, series[..count], default, width, 0, probability, false, fill, values, valid, width - 1);
    }

    // The same rows of a masked form: a row is computed when its last slot is present and at most maxMissing slots of its
    // window are absent (MathBlockMaskedGather.IsAdmissible), over the present values.
    internal static void MaskedWindow(
        int kind,
        ReadOnlySpan<float> series,
        ReadOnlySpan<int> presence,
        int width,
        int maxMissing,
        float probability,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        Run(kind, series, presence, width, maxMissing, probability, false, fill, values, valid, width - 1);
    }

    // sequence.rolling-quantile: output[start] is the quantile of values[start .. start + width - 1].
    internal static void Rolling(ReadOnlySpan<float> series, int width, float probability, Span<float> output) =>
        Run(MathBlockOrderStatistic.Quantile, series, default, width, 0, probability, true, 0.0f, output, default, 0);

    // The window that ends at end is written to values[end - width + 1 + offset]. rolling: the maximum (probability 1) of equal
    // values is the first of them, and a value that is not finite is written as it is; offset is then 0 and fill unused.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void Run(
        int kind,
        ReadOnlySpan<float> series,
        ReadOnlySpan<int> presence,
        int width,
        int maxMissing,
        float probability,
        bool rolling,
        float fill,
        Span<float> values,
        Span<bool> valid,
        int offset)
    {
        var rows = series.Length - width + 1;
        var groupRows = ResolveGroupRows(rows, width);
        var largest = groupRows + width - 1;
        var keyBuffer = Grown(ref keys, largest);
        var spareBuffer = Grown(ref spare, largest);
        var rankBuffer = Grown(ref rankOf, largest);
        var sortedBuffer = Grown(ref sortedValues, largest);
        var wordBuffer = Grown(ref words, (int)MathBlockRankSet.WordCount(largest));
        var countBuffer = Grown(ref counts, (int)MathBlockRankSet.CountLength(largest));
        var histogramBuffer = Grown(ref histogram, HistogramLength);
        var firstMaximum = rolling && probability == 1.0f;

        var cursor = stackalloc int[MathBlockOrderStatistic.Cursors];
        fixed (int* rank = rankBuffer)
        fixed (float* sorted = sortedBuffer)
        fixed (ulong* word = wordBuffer)
        fixed (int* countsPointer = countBuffer)
        fixed (int* present = presence)
        {
            int* activeCounts = kind == MathBlockOrderStatistic.Pseudomedian ||
                kind == MathBlockOrderStatistic.MedianAbsoluteDeviation ||
                kind == MathBlockOrderStatistic.Rank || firstMaximum ? countsPointer : null;
            for (var first = 0; first < rows; first += groupRows)
            {
                var size = Math.Min(groupRows, rows - first) + width - 1;
                Sort(series.Slice(first, size), keyBuffer, spareBuffer, histogramBuffer, rank, sorted);
                MathBlockRankSet.Clear(word, activeCounts, size);
                var members = 0;
                var prefixWidth = width - MathBlockSampleSizes.Single;
                for (var position = 0; position < prefixWidth; position++)
                {
                    if (present == null || present[first + position] != 0)
                    {
                        MathBlockRankSet.Add(word, activeCounts, size, rank[position]);
                        members++;
                    }
                }
                // The cursors are placed at the group's first computed row and follow every change of the set from then on.
                var started = false;
                for (var position = width - 1; position < size; position++)
                {
                    var here = present == null || present[first + position] != 0;
                    if (here)
                    {
                        MathBlockRankSet.Add(word, activeCounts, size, rank[position]);
                        members++;
                        if (started)
                            MathBlockOrderStatistic.Track(cursor, rank[position], 1);
                    }
                    var computed = MathBlockMaskedGather.IsAdmissible(here, width, members, maxMissing);
                    var result = fill;
                    if (computed && kind == MathBlockOrderStatistic.Rank)
                    {
                        result = MathBlockOrderStatistic.LastRank(word, activeCounts, size, sorted, rank[position]);
                    }
                    else if (computed)
                    {
                        if (!started)
                            MathBlockOrderStatistic.Start(kind, word, activeCounts, size, members, probability, cursor);
                        started = true;
                        result = firstMaximum
                            ? MathBlockOrderStatistic.FirstMaximum(word, activeCounts, size, sorted, members)
                            : MathBlockOrderStatistic.Value(kind, word, activeCounts, size, sorted, members, probability, cursor);
                    }
                    var row = first + position - (width - 1) + offset;
                    if (rolling)
                    {
                        values[row] = result;
                    }
                    else
                    {
                        var finite = computed && float.IsFinite(result);
                        if (!values.IsEmpty)
                            values[row] = finite ? result : fill;
                        if (!valid.IsEmpty)
                            valid[row] = finite;
                    }
                    if (present == null || present[first + position - width + 1] != 0)
                    {
                        MathBlockRankSet.Remove(word, activeCounts, size, rank[position - width + 1]);
                        members--;
                        if (started)
                            MathBlockOrderStatistic.Track(cursor, rank[position - width + 1], -1);
                    }
                }
            }
        }
    }

    // The ranks of a group: a stable radix sort of the keys on their value part, so equal values keep their positions' order.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void Sort(ReadOnlySpan<float> group, ulong[] from, ulong[] to, int[] histogramBuffer, int* rank, float* sorted)
    {
        var size = group.Length;
        var digits = histogramBuffer.AsSpan(0, HistogramLength);
        digits.Clear();
        for (var position = 0; position < size; position++)
        {
            var key = MathBlockOrderStatistic.Key(group[position], position);
            from[position] = key;
            digits[(int)(key >> 32) & (Digits - 1)]++;
            digits[Digits + ((int)(key >> (32 + DigitBits)) & (Digits - 1))]++;
            digits[(2 * Digits) + (int)(key >> (32 + (2 * DigitBits)))]++;
        }
        for (var pass = 0; pass < PassCount; pass++)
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

    private static int ResolveGroupRows(int rows, int width)
    {
        var scaledRows = 4L * width;
        long targetGroupRows;
        if (scaledRows < FewestGroupRows)
        {
            MathBlockTrace.RecordLimit(37, scaledRows, FewestGroupRows);
            targetGroupRows = FewestGroupRows;
        }
        else
        {
            targetGroupRows = scaledRows;
        }

        return (int)Math.Min(rows, targetGroupRows);
    }

    internal static T[] Grown<T>(ref T[]? buffer, int length)
    {
        if (buffer is null || buffer.Length < length)
            buffer = new T[length];
        return buffer;
    }
}
