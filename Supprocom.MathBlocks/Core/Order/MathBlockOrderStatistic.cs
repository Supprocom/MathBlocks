namespace Supprocom.MathBlocks;

// The order statistics of one window held as a set of ranks (MathBlockRankSet) over a group: sorted[r] is the value of rank r, the
// group's values ordered by (value, position) with -0 equal to +0. The k-th smallest member is therefore the k-th element of the stable
// sort of the window, and every result has the bits of the source's expression on that sort. Plain static methods over pointers, one
// source for CoreCLR and the device.
internal static unsafe class MathBlockOrderStatistic
{
    // The kinds: vector.quantile (and vector.median at probability 0.5), statistics.interquartile-range,
    // statistics.median-absolute-deviation, statistics.pseudomedian and vector.rank at the window's last value (LastRank; it needs no cursors).
    internal const int Quantile = 0;
    internal const int InterquartileRange = 1;
    internal const int MedianAbsoluteDeviation = 2;
    internal const int Pseudomedian = 3;
    internal const int Rank = 4;

    // UGG override: UGG7001
    // Why: windows up to ShortWidthLimit sort smaller groups so two blocks per multiprocessor stay in cache.
    internal const long ShortWidthLimit = 32L;
    // UGG override: UGG7001
    // Why: short windows (at most ShortWidthLimit) assign 8 window rows per lane to keep working sets in cache.
    internal const long ShortRowsPerLane = 8L;
    // UGG override: UGG7001
    // Why: wider windows assign 16 window rows per lane to amortize sorting and rank-set setup across more sliding rows.
    internal const long WideRowsPerLane = 16L;

    // The scratch of the order-statistic windows, one formula for the plan and the device. A block of lanes threads takes a
    // group of at most GroupRows window ends at a time: 8 rows per thread up to width 32, 16 rows per thread above it, and at
    // least four widths so that building a thread's set and sorting the rows before the group stay below the sliding. A launch
    // with more blocks than such groups takes smaller ones, down to four widths (WindowModule). The group and the width - 1
    // values before it, never more than the series has (rows), are its capacity.
    internal static long GroupRows(long width, long lanes)
    {
        long rowsPerLane = width > 0L && width <= ShortWidthLimit ? ShortRowsPerLane : WideRowsPerLane;
        long byLanes = rowsPerLane * lanes;
        long byWidth = 4L * width;
        return byLanes > byWidth ? byLanes : byWidth;
    }

    // Bytes of one thread's set of ranks below capacity (MathBlockRankSet: the words, then the coarse and the block counts)
    // and its cursors, a multiple of 8.
    internal static long SetBytes(long capacity)
    {
        long words = (capacity + 63L) / 64L;
        long counts = (capacity + 16383L) / 16384L + (capacity + 511L) / 512L;
        return (8L * words + 4L * (counts + Cursors) + 7L) / 8L * 8L;
    }

    // Bytes of one block's scratch: two arrays of 64-bit sort keys over the capacity, or in their place the ranks and sorted
    // values (8 bytes per value) and one set per thread. Both are linear in the capacity.
    internal static long PoolBytes(long rows, long width, int lanes)
    {
        long capacity = GroupRows(width, lanes) + width - 1L;
        capacity = rows < capacity ? rows : capacity;
        long keys = 16L * capacity;
        long sets = 8L * capacity + lanes * SetBytes(capacity);
        return sets > keys ? sets : keys;
    }

    // One thread's share of PoolBytes in 4-byte scratch values, an even number.
    internal static long ScratchValues(long rows, long width, int lanes)
    {
        long values = (PoolBytes(rows, width, lanes) + 4L * lanes - 1L) / (4L * lanes);
        return (values + 1L) / 2L * 2L;
    }

    // The sort key of the value at a position: unsigned order of the keys is (value, position) with -0 equal to +0, and with
    // every NaN equal and below all numbers, as float.CompareTo orders them.
    internal static ulong Key(float value, int position)
    {
        var bits = value == 0.0f ? 0 : System.BitConverter.SingleToInt32Bits(value);
        var order = bits < 0 ? ~(uint)bits : (uint)bits | 0x80000000u;
        if (float.IsNaN(value))
            order = 0u;
        return ((ulong)order << 32) | (uint)position;
    }

    internal static float Value(
        int kind, ulong* words, int* counts, int capacity, float* sorted, int width, float probability, int* cursor)
    {
        if (kind == Pseudomedian)
            return PseudomedianOfSamples(words, counts, capacity, sorted, width);
        var at = kind == Quantile ? probability : (kind == InterquartileRange ? 0.25f : 0.5f);
        var rank = Seek(words, cursor, 0, Place(kind, 0, width, probability), width);
        var first = Interpolate(words, sorted, rank, width, at);
        if (kind == Quantile)
            return first;
        if (kind == InterquartileRange)
        {
            rank = Seek(words, cursor, 1, Place(kind, 1, width, probability), width);
            return Interpolate(words, sorted, rank, width, 0.75f) - first;
        }
        return Deviation(words, counts, capacity, sorted, width, first);
    }

    // The samples of MathBlockPseudomedian are order statistics of the window. Their places ascend, so one walk over the words
    // from the smallest member's finds them all, and the largest member after them: before counts the members below word,
    // and whole coarse blocks and blocks below a place are passed by their counts.
    private static float PseudomedianOfSamples(ulong* words, int* counts, int capacity, float* sorted, int width)
    {
        var count = MathBlockPseudomedian.Count(width);
        float* samples = stackalloc float[MathBlockPseudomedian.Samples];
        var smallest = MathBlockRankSet.Kth(words, counts, capacity, 0);
        var largest = smallest;
        var word = smallest >> 6;
        var before = 0;
        var members = MathBlockBitCount.Of(words[word]);
        for (var index = 0; index <= count; index++)
        {
            var place = index < count ? MathBlockPseudomedian.Rank(index, count, width) : width - 1;
            while (before + members <= place)
            {
                before += members;
                word++;
                if (counts != null)
                {
                    // A coarse block is 256 words and a block 8 (MathBlockRankSet).
                    while ((word & 255) == 0 && before + counts[word >> 8] <= place)
                    {
                        before += counts[word >> 8];
                        word += 256;
                    }
                    var blocks = counts + MathBlockRankSet.CoarseLength(capacity);
                    while ((word & 7) == 0 && before + blocks[word >> 3] <= place)
                    {
                        before += blocks[word >> 3];
                        word += 8;
                    }
                }
                members = MathBlockBitCount.Of(words[word]);
            }
            var rank = (word << 6) + MathBlockRankSet.Kth(words + word, null, 0, place - before);
            if (index < count)
                samples[index] = sorted[rank] + 0.0f;
            else
                largest = rank;
        }
        return MathBlockPseudomedian.Value(samples, count, width, sorted, words, smallest, largest);
    }

    // UGG override: UGG7001
    // Why: sliding a full window keeps two cursor pairs (4 ints): the ranks at the kind's two lower probabilities, then the
    // count of members below each. Start places them on the first full window, Track updates counts across removal (-1) or
    // addition (1), and Value walks them to their places instead of searching each row.
    internal const int Cursors = 4;

    internal static void Start(int kind, ulong* words, int* counts, int capacity, int width, float probability, int* cursor)
    {
        var place = Place(kind, 0, width, probability);
        cursor[0] = MathBlockRankSet.Kth(words, counts, capacity, place);
        cursor[2] = place;
        if (kind == InterquartileRange)
        {
            var secondPlace = Place(kind, 1, width, probability);
            cursor[1] = MathBlockRankSet.Kth(words, counts, capacity, secondPlace);
            cursor[3] = secondPlace;
        }
        else
        {
            cursor[1] = -1;
            cursor[3] = 0;
        }
    }

    internal static void Track(int* cursor, int changed, int change)
    {
        if (changed < cursor[0])
            cursor[2] += change;
        if (changed < cursor[1])
            cursor[3] += change;
    }

    private static int Place(int kind, int side, int width, float probability)
    {
        var at = kind == Quantile ? probability : (kind == InterquartileRange ? (side == 0 ? 0.25f : 0.75f) : 0.5f);
        return (int)System.MathF.Floor(at * (width - 1));
    }

    // The member of the cursor's side, walked to the place-th smallest of the width members.
    private static int Seek(ulong* words, int* cursor, int side, int place, int width)
    {
        var rank = cursor[side];
        var below = cursor[2 + side];
        if ((words[rank >> 6] & (1UL << (rank & 63))) == 0UL)
        {
            if (below < width)
            {
                rank = MathBlockRankSet.Next(words, rank);
            }
            else
            {
                rank = MathBlockRankSet.Previous(words, rank);
                below--;
            }
        }
        for (; below < place; below++)
            rank = MathBlockRankSet.Next(words, rank);
        for (; below > place; below--)
            rank = MathBlockRankSet.Previous(words, rank);
        cursor[side] = rank;
        cursor[2 + side] = below;
        return rank;
    }

    // The interpolation between the member at rank, the floor(probability * (width - 1))-th smallest, and the next one.
    private static float Interpolate(ulong* words, float* sorted, int rank, int width, float probability)
    {
        var position = probability * (width - 1);
        var lower = (int)System.MathF.Floor(position);
        var upper = (int)System.MathF.Ceiling(position);
        var weight = position - lower;
        var lowerValue = sorted[rank];
        // UGG override: UGG7001
        // Why: a width-1 window has only one member, so there is no next member to interpolate with.
        if (width == 1)
            return lowerValue;
        var upperValue = upper == lower ? lowerValue : sorted[MathBlockRankSet.Next(words, rank)];
        return lowerValue * (1.0f - weight) + upperValue * weight;
    }

    // The average 1-based rank, among the members, of the value of the member at rank, as vector.rank takes it: the members below
    // the first rank of the group with an equal value are the lower ones, those below the first greater value the lower and
    // equal ones. The searches count a NaN below every number, where the keys put it.
    internal static float LastRank(ulong* words, int* counts, int capacity, float* sorted, int rank)
    {
        var value = sorted[rank];
        var first = 0;
        var high = rank;
        while (first < high)
        {
            var middle = first + ((high - first) >> 1);
            if (!(sorted[middle] >= value))
                first = middle + 1;
            else
                high = middle;
        }
        var after = rank + 1;
        var end = capacity;
        while (after < end)
        {
            var middle = after + ((end - after) >> 1);
            if (!(sorted[middle] > value))
                after = middle + 1;
            else
                end = middle;
        }
        var lower = MathBlockRankSet.CountBelow(words, counts, capacity, first);
        var through = MathBlockRankSet.CountBelow(words, counts, capacity, after);
        return (lower + 1f + through) / 2f;
    }

    // The maximum as the rolling forms take it: the first of the equal values, which only -0 and +0 tell apart.
    internal static float FirstMaximum(ulong* words, int* counts, int capacity, float* sorted, int width)
    {
        var rank = MathBlockRankSet.Kth(words, counts, capacity, width - 1);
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
        var earliest = MathBlockRankSet.CountBelow(words, counts, capacity, low);
        return sorted[MathBlockRankSet.Kth(words, counts, capacity, earliest)];
    }

    // |v - median| of the window's k-th smallest member.
    private static float Distance(ulong* words, int* counts, int capacity, float* sorted, int k, float median)
    {
        var difference = sorted[MathBlockRankSet.Kth(words, counts, capacity, k)] - median;
        // The absolute value: the sign bit cleared.
        return System.BitConverter.Int32BitsToSingle(System.BitConverter.SingleToInt32Bits(difference) & int.MaxValue);
    }

    // The median of |v - median|. The members up to split - 1 are not above the median and those from split on not below it, so their
    // distances are two ascending runs: left(i) = distance of member split - 1 - i and right(j) = distance of member split + j.
    // The first lower + 1 distances of the merged runs take `taken` from the left run, found by bisection.
    private static float Deviation(ulong* words, int* counts, int capacity, float* sorted, int width, float median)
    {
        var position = 0.5f * (width - 1);
        var lower = (int)System.MathF.Floor(position);
        var upper = (int)System.MathF.Ceiling(position);
        var weight = position - lower;
        // UGG override: UGG7001
        // Why: a width-1 window has no split element at index 1; its median absolute deviation is the single member's distance.
        if (width == 1)
            return Distance(words, counts, capacity, sorted, 0, median);
        var split = lower + 1;
        // The interpolation of two equal or adjacent subnormal values can round outside them; then the split is counted.
        if (!(sorted[MathBlockRankSet.Kth(words, counts, capacity, lower)] <= median &&
              sorted[MathBlockRankSet.Kth(words, counts, capacity, split)] >= median))
        {
            var low = 0;
            var high = capacity;
            while (low < high)
            {
                var middle = low + ((high - low) >> 1);
                // A NaN of an absent slot is in the group, below every number.
                if (!(sorted[middle] >= median))
                    low = middle + 1;
                else
                    high = middle;
            }
            split = MathBlockRankSet.CountBelow(words, counts, capacity, low);
        }
        var take = lower + 1;
        var right = width - split;
        var from = take > right ? take - right : 0;
        var to = take < split ? take : split;
        while (from < to)
        {
            var middle = from + ((to - from) >> 1);
            if (Distance(words, counts, capacity, sorted, split - 1 - middle, median) <
                Distance(words, counts, capacity, sorted, split + lower - middle, median))
                from = middle + 1;
            else
                to = middle;
        }
        var taken = from;
        var fromRight = take - taken;
        var lowerValue = 0.0f;
        if (taken > 0)
            lowerValue = Distance(words, counts, capacity, sorted, split - taken, median);
        if (fromRight > 0)
            lowerValue = System.MathF.Max(lowerValue, Distance(words, counts, capacity, sorted, split + fromRight - 1, median));
        var upperValue = lowerValue;
        if (upper != lower)
        {
            upperValue = float.PositiveInfinity;
            if (taken < split)
                upperValue = Distance(words, counts, capacity, sorted, split - 1 - taken, median);
            if (fromRight < right)
                upperValue = System.MathF.Min(upperValue, Distance(words, counts, capacity, sorted, split + fromRight, median));
        }
        return lowerValue * (1.0f - weight) + upperValue * weight;
    }
}
