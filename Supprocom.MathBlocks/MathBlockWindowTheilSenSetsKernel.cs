using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The Theil-Sen slope windows as order statistics over sets of ranks, with the slopes, distances and bits of
// MathBlockTheilSen. The slopes of a window are one sliding window of slopes for each distance, whose union has one median.
// The window ends are taken in groups: a group's slopes are computed and sorted once (MathBlockOrderRows.Sort), and each row
// sets and clears the bits of one slope per distance in a set of ranks (MathBlockRankSet) and follows the median with a
// cursor. The slope of the pair whose left row is left, at the distance of index i, has the position left * distances + i in
// its group. A pair that is not counted is NaN there and a pair without a finite difference or slope +infinity; neither
// enters the set.
internal sealed unsafe class MathBlockWindowTheilSenSetsKernel : MathBlockWindowKernel
{
    [ThreadStatic] private static float[]? slopes;
    [ThreadStatic] private static ulong[]? keys;
    [ThreadStatic] private static ulong[]? spare;
    [ThreadStatic] private static int[]? rankOf;
    [ThreadStatic] private static float[]? sortedValues;
    [ThreadStatic] private static ulong[]? words;
    [ThreadStatic] private static int[]? histogram;

    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var first = inputs[0].AsVector().Span;
        var second = inputs[1].AsVector().Span;
        // UGG override: UGG7001
        // Why: a Theil-Sen slope needs at least 2 points to form one pair.
        if (width < 2 || width > MathBlockWindowWidth.TheilSenSlope)
        {
            MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
            return;
        }

        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        if (count >= width)
            Rows(first[..count], second[..count], width, fill, values, valid);
    }

    // Rows width - 1 .. x.Length - 1.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void Rows(
        ReadOnlySpan<float> x,
        ReadOnlySpan<float> y,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var distances = MathBlockTheilSen.LagCount(width);
        var lags = stackalloc int[MathBlockTheilSen.DistanceCount];
        var previous = 0;
        for (var index = 0; index < distances; index++)
        {
            previous = MathBlockTheilSen.NextLag(width, index, previous);
            lags[index] = previous;
        }

        var ends = x.Length - width + 1;
        var groupRows = (int)Math.Min(ends, Math.Max(MathBlockOrderRows.FewestGroupRows / distances, 4L * width));
        var largest = checked((groupRows + width - 1) * distances);
        var slopeBuffer = MathBlockOrderRows.Grown(ref slopes, largest);
        var keyBuffer = MathBlockOrderRows.Grown(ref keys, largest);
        var spareBuffer = MathBlockOrderRows.Grown(ref spare, largest);
        var rankBuffer = MathBlockOrderRows.Grown(ref rankOf, largest);
        var sortedBuffer = MathBlockOrderRows.Grown(ref sortedValues, largest);
        var wordBuffer = MathBlockOrderRows.Grown(ref words, (int)MathBlockRankSet.WordCount(largest));
        var histogramBuffer = MathBlockOrderRows.Grown(ref histogram, MathBlockOrderRows.HistogramLength);

        var cursor = stackalloc int[MathBlockOrderStatistic.Cursors];
        fixed (float* xs = x)
        fixed (float* ys = y)
        fixed (int* rank = rankBuffer)
        fixed (float* sorted = sortedBuffer)
        fixed (ulong* word = wordBuffer)
        {
            for (var first = 0; first < ends; first += groupRows)
            {
                var size = Math.Min(groupRows, ends - first) + width - 1;
                var capacity = size * distances;
                Slopes(xs + first, ys + first, size, lags, distances, slopeBuffer);
                MathBlockOrderRows.Sort(slopeBuffer.AsSpan(0, capacity), keyBuffer, spareBuffer, histogramBuffer, rank, sorted);
                MathBlockRankSet.Clear(word, null, capacity);
                var members = 0;
                var badSlopes = 0;
                var badRows = 0;
                // The cursor is placed at the group's first computed row and follows every change of the set from then on.
                var started = false;
                for (var row = 0; row < size; row++)
                {
                    badRows += MathBlockTheilSen.BadRow(xs, ys, first + row);
                    for (var index = 0; index < distances; index++)
                    {
                        var left = row - lags[index];
                        if (left < 0)
                            continue;
                        var place = rank[left * distances + index];
                        var slope = sorted[place];
                        if (float.IsFinite(slope))
                        {
                            MathBlockRankSet.Add(word, null, capacity, place);
                            members++;
                            if (started)
                                MathBlockOrderStatistic.Track(cursor, place, 1);
                        }
                        else if (slope == float.PositiveInfinity)
                        {
                            badSlopes++;
                        }
                    }

                    var leaving = row - width + 1;
                    if (leaving < 0)
                        continue;
                    var result = float.NaN;
                    if (badRows == 0 && badSlopes == 0 && members > 0)
                    {
                        var lower = (members - 1) >> 1;
                        if (!started)
                        {
                            cursor[0] = MathBlockRankSet.Kth(word, null, capacity, lower);
                            cursor[MathBlockOrderStatistic.Cursors / 2] = lower;
                            started = true;
                        }

                        var middle = MathBlockOrderStatistic.Seek(word, capacity, cursor, 0, lower, members);
                        result = sorted[middle];
                        if ((members & 1) == 0)
                            result = MathBlockPseudomedian.Middle(result, sorted[MathBlockRankSet.Next(word, capacity, middle)]);
                    }

                    MathBlockWindowSliceKernel.StoreRow(first + row, result, fill, values, valid);
                    // The pairs whose left row is the window's first one leave, one at each distance.
                    for (var index = 0; index < distances; index++)
                    {
                        var place = rank[leaving * distances + index];
                        var slope = sorted[place];
                        if (float.IsFinite(slope))
                        {
                            MathBlockRankSet.Remove(word, null, capacity, place);
                            members--;
                            if (started)
                                MathBlockOrderStatistic.Track(cursor, place, -1);
                        }
                        else if (slope == float.PositiveInfinity)
                        {
                            badSlopes--;
                        }
                    }

                    badRows -= MathBlockTheilSen.BadRow(xs, ys, first + leaving);
                }
            }
        }
    }

    // The slopes of a group of size rows, by position. A pair that ends past the group is not counted.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void Slopes(float* x, float* y, int size, int* lags, int distances, float[] output)
    {
        var position = 0;
        for (var left = 0; left < size; left++)
        {
            for (var index = 0; index < distances; index++)
            {
                var right = left + lags[index];
                var value = float.NaN;
                if (right < size)
                {
                    var slope = 0.0f;
                    var kind = MathBlockTheilSen.Classify(x, y, left, right, &slope);
                    if (kind == MathBlockTheilSen.Counted)
                        value = slope;
                    else if (kind == MathBlockTheilSen.Bad)
                        value = float.PositiveInfinity;
                }

                output[position++] = value;
            }
        }
    }
}
