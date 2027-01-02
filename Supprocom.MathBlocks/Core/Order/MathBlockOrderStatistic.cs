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

    // Bytes of one thread's set of ranks below capacity (MathBlockRankSet: the words with their two levels, then the coarse and
    // the block counts)
    // and its cursors, a multiple of 8.
    internal static long SetBytes(long capacity)
    {
        long words = MathBlockRankSet.WordCount(capacity);
        long counts = MathBlockRankSet.CountLength(capacity);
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
        var rank = Seek(words, capacity, cursor, 0, Place(kind, 0, width, probability), width);
        var first = Interpolate(words, capacity, sorted, rank, width, at);
        if (kind == Quantile)
            return first;
        if (kind == InterquartileRange)
        {
            rank = Seek(words, capacity, cursor, 1, Place(kind, 1, width, probability), width);
            return Interpolate(words, capacity, sorted, rank, width, 0.75f) - first;
        }
        return Deviation(words, counts, capacity, sorted, width, first, cursor);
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
                        // UGG override: UGG7001
                        // Why: a coarse block is 256 words.
                        word += 256;
                    }
                    var blocks = counts + MathBlockRankSet.CoarseLength(capacity);
                    while ((word & 7) == 0 && before + blocks[word >> 3] <= place)
                    {
                        before += blocks[word >> 3];
                        // UGG override: UGG7001
                        // Why: a block is 8 words.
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
        return MathBlockPseudomedian.Value(samples, count, width, sorted, words, capacity, smallest, largest);
    }

    // UGG override: UGG7001
    // Why: sliding a window keeps three cursors (6 ints): three ranks, then the count of members below each. The first is at the
    // kind's probability; the second at the interquartile range's upper one, or with the third at the two ends of the median
    // absolute deviation's run of nearest members. Start places them on the first computed window, Track updates counts across
    // removal (-1) or addition (1), and Value walks them to their places instead of searching each row.
    internal const int Cursors = 6;

    internal static void Start(int kind, ulong* words, int* counts, int capacity, int width, float probability, int* cursor)
    {
        // UGG override: UGG7001
        // Why: half of the numbers are ranks and half are places.
        for (var side = 0; side < Cursors / 2; side++)
        {
            var rank = -1;
            var place = 0;
            if (side == 0 || kind == MedianAbsoluteDeviation || (side == 1 && kind == InterquartileRange))
            {
                place = Place(kind, side, width, probability);
                rank = MathBlockRankSet.Kth(words, counts, capacity, place);
            }
            cursor[side] = rank;
            cursor[Cursors / 2 + side] = place;
        }
    }

    internal static void Track(int* cursor, int changed, int change)
    {
        if (changed < cursor[0])
            cursor[3] += change;
        if (changed < cursor[1])
            cursor[4] += change;
        if (changed < cursor[2])
            cursor[5] += change;
    }

    private static int Place(int kind, int side, int width, float probability)
    {
        // The deviation's run of width / 2 rounded up members starts in the middle of the places it can take.
        if (kind == MedianAbsoluteDeviation && side > 0)
        {
            var lower = (width - 1) / 2;
            var from = (width - 1 - lower) / 2;
            // UGG override: UGG7001
            // Why: side 1 is the first member of the run and side 2 the last.
            return side == 1 ? from : from + lower;
        }
        var at = kind == Quantile ? probability : (kind == InterquartileRange ? (side == 0 ? 0.25f : 0.75f) : 0.5f);
        return (int)System.MathF.Floor(at * (width - 1));
    }

    // The member of the cursor's side, walked to the place-th smallest of the width members.
    internal static int Seek(ulong* words, int capacity, int* cursor, int side, int place, int width)
    {
        var rank = cursor[side];
        var below = cursor[3 + side];
        if ((words[rank >> 6] & (1UL << (rank & 63))) == 0UL)
        {
            if (below < width)
            {
                rank = MathBlockRankSet.Next(words, capacity, rank);
            }
            else
            {
                rank = MathBlockRankSet.Previous(words, capacity, rank);
                below--;
            }
        }
        for (; below < place; below++)
            rank = MathBlockRankSet.Next(words, capacity, rank);
        for (; below > place; below--)
            rank = MathBlockRankSet.Previous(words, capacity, rank);
        cursor[side] = rank;
        cursor[3 + side] = below;
        return rank;
    }

    // The interpolation between the member at rank, the floor(probability * (width - 1))-th smallest, and the next one.
    private static float Interpolate(ulong* words, int capacity, float* sorted, int rank, int width, float probability)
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
        var upperValue = upper == lower ? lowerValue : sorted[MathBlockRankSet.Next(words, capacity, rank)];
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

    // |v - median|.
    private static float Distance(float value, float median)
    {
        var difference = value - median;
        // The absolute value: the sign bit cleared.
        return System.BitConverter.Int32BitsToSingle(System.BitConverter.SingleToInt32Bits(difference) & int.MaxValue);
    }

    // UGG override: UGG7001
    // Why: up to this many places the deviation's run is moved by walking the members; a longer step finds its member by its
    // place, whose cost does not grow with the step. It changes speed and no result bit.
    private const int LongestWalk = 64;

    // The member step - 1 places before a member, which is the one at the given place.
    private static int Before(ulong* words, int* counts, int capacity, int member, int step, int place) =>
        step > LongestWalk
            ? MathBlockRankSet.Kth(words, counts, capacity, place)
            : MathBlockRankSet.Retreat(words, capacity, member, step - 1);

    // The member step - 1 places after a member, which is the one at the given place.
    private static int After(ulong* words, int* counts, int capacity, int member, int step, int place) =>
        step > LongestWalk
            ? MathBlockRankSet.Kth(words, counts, capacity, place)
            : MathBlockRankSet.Advance(words, capacity, member, step - 1);

    // The two walks change the same ten numbers, so they stay in one function.
#pragma warning disable MA0051
    // The median of |v - median|. The lower + 1 members nearest to the median are neighbours in the sorted order, the places
    // from .. from + lower, held by cursors 1 and 2. The run starts at the last row's place and moves down while the member
    // under it is nearer than its last one, then up while the member over it is not farther than its first one. A NaN member
    // is below all numbers and its distance compares false, so a run that holds one moves up. Cursor 0 holds the median's
    // member.
    private static float Deviation(
        ulong* words, int* counts, int capacity, float* sorted, int width, float median, int* cursor)
    {
        var position = 0.5f * (width - 1);
        var lower = (int)System.MathF.Floor(position);
        var upper = (int)System.MathF.Ceiling(position);
        var weight = position - lower;
        var most = width - 1 - lower;
        var from = cursor[4] < most ? cursor[4] : most;
        var first = Seek(words, capacity, cursor, 1, from, width);
        var last = Seek(words, capacity, cursor, 2, from + lower, width);
        var firstDistance = Distance(sorted[first], median);
        var lastDistance = Distance(sorted[last], median);
        // The members next to the run and their distances, infinite where there is none.
        var previous = from > 0 ? MathBlockRankSet.Previous(words, capacity, first) : 0;
        var next = from < most ? MathBlockRankSet.Next(words, capacity, last) : 0;
        var under = from > 0 ? Distance(sorted[previous], median) : float.PositiveInfinity;
        var over = from < most ? Distance(sorted[next], median) : float.PositiveInfinity;
        // While the median lies between its two members, a run reaches from a member not above it to one not below it, so
        // each comparison holds up to one place and not past it. The steps then grow with the members already passed (1, 1,
        // 2, 4, ...) and halve after the first one that is too long. Only halving subnormal members can round the median
        // outside them; the steps then stay 1.
        var middle = sorted[cursor[0]];
        var above = upper != lower ? sorted[MathBlockRankSet.Next(words, capacity, cursor[0])] : middle;
        var grows = !(median < middle || median > above);
        var step = 1;
        var passed = 0;
        var growing = true;
        while (step > 0)
        {
            if (step <= from)
            {
                // The run step places down starts at head, and tail leaves it on the last of those places.
                // Their places among the members are from - step and from + lower - step + 1.
                var head = Before(words, counts, capacity, previous, step, from - step);
                var tail = Before(words, counts, capacity, last, step, from + lower - step + 1);
                var headDistance = Distance(sorted[head], median);
                var tailDistance = Distance(sorted[tail], median);
                if (headDistance < tailDistance)
                {
                    from -= step;
                    passed += step;
                    first = head;
                    next = tail;
                    last = MathBlockRankSet.Previous(words, capacity, tail);
                    over = tailDistance;
                    lastDistance = Distance(sorted[last], median);
                    firstDistance = headDistance;
                    previous = from > 0 ? MathBlockRankSet.Previous(words, capacity, first) : 0;
                    under = from > 0 ? Distance(sorted[previous], median) : float.PositiveInfinity;
                    step = growing ? (grows ? passed : 1) : step >> 1;
                    continue;
                }
            }
            growing = false;
            // UGG override: UGG7001
            // Why: the step halves after the first one that is too long.
            step >>= 1;
        }
        step = 1;
        passed = 0;
        growing = true;
        while (step > 0)
        {
            if (step <= most - from)
            {
                // The run step places up ends at tail, and head leaves it on the last of those places.
                // Their places among the members are from + step - 1 and from + lower + step.
                var head = After(words, counts, capacity, first, step, from + step - 1);
                var tail = After(words, counts, capacity, next, step, from + lower + step);
                var headDistance = Distance(sorted[head], median);
                var tailDistance = Distance(sorted[tail], median);
                if (!(tailDistance > headDistance))
                {
                    from += step;
                    passed += step;
                    last = tail;
                    first = MathBlockRankSet.Next(words, capacity, head);
                    under = headDistance;
                    firstDistance = Distance(sorted[first], median);
                    lastDistance = tailDistance;
                    next = from < most ? MathBlockRankSet.Next(words, capacity, last) : 0;
                    over = from < most ? Distance(sorted[next], median) : float.PositiveInfinity;
                    step = growing ? (grows ? passed : 1) : step >> 1;
                    continue;
                }
            }
            growing = false;
            // UGG override: UGG7001
            // Why: the step halves after the first one that is too long.
            step >>= 1;
        }
        cursor[1] = first;
        cursor[2] = last;
        cursor[4] = from;
        cursor[5] = from + lower;
        var lowerValue = System.MathF.Max(firstDistance, lastDistance);
        var upperValue = lowerValue;
        if (upper != lower)
        {
            upperValue = under;
            if (from < most)
                upperValue = System.MathF.Min(upperValue, over);
        }
        return lowerValue * (1.0f - weight) + upperValue * weight;
    }
#pragma warning restore MA0051
}
