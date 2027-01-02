namespace Supprocom.MathBlocks;

// The Theil-Sen slope of trailing windows, the one route of CoreCLR and the device (window.statistics.theil-sen-slope and its
// validity form): the median of the pair slopes (y[j] - y[i]) / (x[j] - x[i]) with x[j] != x[i] over pairs at eight fixed
// distances across the window (all distances for widths up to nine, so those widths are exact). Zeros are held as +0, so the
// median depends only on the numeric values.
// A window that moves by one row gains one pair and loses one at each distance, so the slopes are not collected again: a
// thread keeps a sorted bracket of the distinct slopes around the median, with their copies and the number of slopes below
// it. Where the median leaves the bracket, one pass over the window's pairs collects the bracket again around a new pivot.
// The state is held by the caller: FloatState floats (the distinct slopes with low < slope < high, ascending, then low and
// high: slopes <= low are below the bracket, slopes >= high above it) and IntState ints (the copies of each held slope, the
// counts named below and the distances).
// Plain static methods over pointers, one source for CoreCLR and the device.
internal static unsafe class MathBlockTheilSen
{
    // Windows with more than DistanceCount lags sample 8 fixed lags spanning roughly 12% to 71% of the window width.
    internal const int DistanceCount = 8;

    // The distinct slopes a bracket holds: 32 on each side of a pivot after a pass over the window. A move of one row changes
    // at most 16 slopes, so the median stays inside for many rows, and the state stays small enough for a thread's stack.
    private const int Capacity = 64;

    private enum FloatSlot
    {
        Low = Capacity,
        High,
        Count
    }

    private enum IntSlot
    {
        Below = Capacity,
        Held,
        Inside,
        Slopes,
        BadRows,
        BadSlopes,
        Lags
    }

    // The floats and the ints of one thread's state.
    internal const int FloatState = (int)FloatSlot.Count;
    internal const int IntState = (int)IntSlot.Lags + DistanceCount;

    // Places in the float state after the held slopes.
    private const int Low = (int)FloatSlot.Low;
    private const int High = (int)FloatSlot.High;

    // Places in the int state after the copies: the slopes <= low, the held slopes, the sum of their copies, all slopes of the
    // window, its rows with a value that is not finite, its pairs without a finite difference or slope, and the distances.
    private const int Below = (int)IntSlot.Below;
    private const int Held = (int)IntSlot.Held;
    private const int Inside = (int)IntSlot.Inside;
    private const int Slopes = (int)IntSlot.Slopes;
    private const int BadRows = (int)IntSlot.BadRows;
    private const int BadSlopes = (int)IntSlot.BadSlopes;
    private const int Lags = (int)IntSlot.Lags;

    // The kinds of a pair.
    internal const int Counted = 0;
    private const int NotCounted = 1;
    internal const int Bad = 2;

    // Sets the state to the window of width >= 2 values ending at end.
    internal static void Begin(float* x, float* y, int end, int width, float* held, int* tally)
    {
        int distances = LagCount(width);
        int previous = 0;
        for (int index = 0; index < distances; index++)
        {
            previous = NextLag(width, index, previous);
            tally[Lags + index] = previous;
        }

        tally[Below] = 0;
        tally[Held] = 0;
        tally[Inside] = 0;
        tally[Slopes] = 0;
        tally[BadRows] = 0;
        tally[BadSlopes] = 0;
        held[Low] = float.NegativeInfinity;
        held[High] = float.PositiveInfinity;
        int first = end - width + 1;
        for (int row = first; row <= end; row++)
            tally[BadRows] += BadRow(x, y, row);
        for (int index = 0; index < distances; index++)
        {
            int lag = tally[Lags + index];
            for (int right = first + lag; right <= end; right++)
                Change(x, y, right - lag, right, true, held, tally);
        }
    }

    // Moves the state from the window ending at end - 1 to the window ending at end.
    internal static void Advance(float* x, float* y, int end, int width, float* held, int* tally)
    {
        int gone = end - width;
        tally[BadRows] += BadRow(x, y, end) - BadRow(x, y, gone);
        int distances = LagCount(width);
        for (int index = 0; index < distances; index++)
        {
            int lag = tally[Lags + index];
            Change(x, y, gone, gone + lag, false, held, tally);
            Change(x, y, end - lag, end, true, held, tally);
        }
    }

    // The median of the slopes of the window ending at end, whose state this is, into *value. Returns false when any window
    // value is non-finite, any difference or slope is non-finite, all sampled pairs have equal x, or the median is non-finite.
    internal static bool Value(float* x, float* y, int end, int width, float* held, int* tally, float* value)
    {
        int slopes = tally[Slopes];
        if (tally[BadRows] != 0 || tally[BadSlopes] != 0 || slopes <= 0)
            return false;
        // The two middle places among the held slopes.
        int lower = ((slopes - 1) >> 1) - tally[Below];
        int upper = (slopes >> 1) - tally[Below];
        if (lower < 0 || upper >= tally[Inside])
        {
            Recentre(x, y, end, width, held, tally);
            lower = ((slopes - 1) >> 1) - tally[Below];
            upper = (slopes >> 1) - tally[Below];
        }

        int at = 0;
        int passed = tally[0];
        while (passed <= lower)
        {
            at++;
            passed += tally[at];
        }

        float median = held[at];
        while (passed <= upper)
        {
            at++;
            passed += tally[at];
        }

        if ((slopes & 1) == 0)
            median = MathBlockPseudomedian.Middle(median, held[at]);
        if (!float.IsFinite(median))
            return false;
        *value = median;
        return true;
    }

    internal static int LagCount(int width)
    {
        int allLags = width - 1;
        if (allLags > DistanceCount)
        {
            MathBlockTrace.RecordLimit(118, allLags, DistanceCount);
            return DistanceCount;
        }

        return allLags;
    }

    internal static int BadRow(float* x, float* y, int row) => float.IsFinite(x[row]) && float.IsFinite(y[row]) ? 0 : 1;

    // The kind of a pair and, where it is counted, its slope: the same for a pair that enters and one that leaves.
    internal static int Classify(float* x, float* y, int left, int right, float* slope)
    {
        float difference = x[right] - x[left];
        if (!float.IsFinite(difference))
            return Bad;
        if (difference == 0.0f)
            return NotCounted;
        float rise = y[right] - y[left];
        float quotient = rise / difference;
        if (!float.IsFinite(quotient))
            return Bad;
        *slope = quotient + 0.0f;
        return Counted;
    }

    // Takes one pair into the window's state, or out of it.
    private static void Change(float* x, float* y, int left, int right, bool enters, float* held, int* tally)
    {
        float slope = 0.0f;
        int kind = Classify(x, y, left, right, &slope);
        if (kind == Bad)
        {
            tally[BadSlopes] += enters ? 1 : -1;
        }
        else if (kind == Counted)
        {
            if (enters)
            {
                tally[Slopes]++;
                Enter(slope, false, 0.0f, held, tally);
            }
            else
            {
                tally[Slopes]--;
                Leave(slope, held, tally);
            }
        }
    }

    // Takes a slope into the bracket. A full bracket first drops the end farther from the median; while a pass collects the
    // bracket around pivot, each side of the pivot (the pivot itself with the lower) keeps its nearest Capacity / 2 slopes.
    private static void Enter(float slope, bool collecting, float pivot, float* held, int* tally)
    {
        while (true)
        {
            if (slope <= held[Low])
            {
                tally[Below]++;
                return;
            }

            if (slope >= held[High])
                return;
            int count = tally[Held];
            int at = Find(slope, held, count);
            if (at < count && held[at] == slope)
            {
                tally[at]++;
                tally[Inside]++;
                return;
            }

            bool full = false;
            bool top;
            if (collecting)
            {
                int notAbove = Find(pivot, held, count);
                if (notAbove < count && held[notAbove] == pivot)
                    notAbove++;
                top = slope > pivot;
                int halfCapacity = Capacity >> 1;
                int sideCount = top ? count - notAbove : notAbove;
                if (sideCount == halfCapacity)
                {
                    MathBlockTrace.RecordLimit(122, sideCount, halfCapacity);
                    full = true;
                }
            }
            else
            {
                if (count == Capacity)
                {
                    MathBlockTrace.RecordLimit(123, count, Capacity);
                    full = true;
                }

                int medianOffset = ((tally[Slopes] - 1) >> 1) - tally[Below];
                top = medianOffset + medianOffset < tally[Inside];
            }

            if (!full)
            {
                for (int index = count; index > at; index--)
                {
                    held[index] = held[index - 1];
                    tally[index] = tally[index - 1];
                }

                held[at] = slope;
                tally[at] = 1;
                tally[Held] = count + 1;
                tally[Inside]++;
                return;
            }

            // The dropped value becomes the end of the bracket, and the slope is classified again.
            if (top)
            {
                held[High] = held[count - 1];
                tally[Inside] -= tally[count - 1];
                tally[Held] = count - 1;
            }
            else
            {
                held[Low] = held[0];
                tally[Below] += tally[0];
                tally[Inside] -= tally[0];
                Remove(0, held, tally);
            }
        }
    }

    private static void Leave(float slope, float* held, int* tally)
    {
        if (slope <= held[Low])
        {
            tally[Below]--;
            return;
        }

        if (slope >= held[High])
        {
            MathBlockTrace.RecordSkip(5);
            return;
        }
        int at = Find(slope, held, tally[Held]);
        tally[at]--;
        tally[Inside]--;
        if (tally[at] == 0)
            Remove(at, held, tally);
    }

    // The first of count held slopes that is not below value.
    private static int Find(float value, float* held, int count)
    {
        int first = 0;
        int last = count;
        while (first < last)
        {
            int middle = (first + last) >> 1;
            if (held[middle] < value)
                first = middle + 1;
            else
                last = middle;
        }

        return first;
    }

    private static void Remove(int at, float* held, int* tally)
    {
        int count = tally[Held] - 1;
        for (int index = at; index < count; index++)
        {
            held[index] = held[index + 1];
            tally[index] = tally[index + 1];
        }

        tally[Held] = count;
    }

    // Collects the bracket again with the median inside, in one pass over the window's pairs. Up to Capacity / 4 places
    // beyond the bracket, the pivot is its end on that side: the pass takes Capacity / 2 distinct slopes past it. Farther out,
    // the pivot is found by bisection first, within Capacity / 4 places of the median.
    private static void Recentre(float* x, float* y, int end, int width, float* held, int* tally)
    {
        int target = (tally[Slopes] - 1) >> 1;
        int lower = target - tally[Below];
        int upper = (tally[Slopes] >> 1) - tally[Below];
        // Above the bracket when the lower place is not below it.
        bool above = lower >= 0;
        int missing = above ? upper - tally[Inside] + 1 : -lower;
        float pivot = above ? held[High] : held[Low];
        int quarterCapacity = Capacity >> 2;
        if (missing > quarterCapacity)
        {
            MathBlockTrace.RecordLimit(120, missing, quarterCapacity);
            int count = tally[Held];
            int largestOrdinal = Ordinal(float.PositiveInfinity) - 1;
            int low = above && count > 0 ? Ordinal(held[count - 1]) : -largestOrdinal;
            int high = !above && count > 0 ? Ordinal(held[0]) : largestOrdinal;
            pivot = Bisect(x, y, end, width, tally, low, high, target);
        }

        tally[Below] = 0;
        tally[Held] = 0;
        tally[Inside] = 0;
        held[Low] = float.NegativeInfinity;
        held[High] = float.PositiveInfinity;
        int first = end - width + 1;
        int distances = LagCount(width);
        for (int index = 0; index < distances; index++)
        {
            int lag = tally[Lags + index];
            for (int right = first + lag; right <= end; right++)
            {
                float slope = 0.0f;
                if (Classify(x, y, right - lag, right, &slope) == Counted)
                    Enter(slope, true, pivot, held, tally);
            }
        }
    }

    // A value within Capacity / 4 places of the target-th slope, from 0, which lies between the floats of the ordinals low and
    // high. Each step counts the slopes not above the middle float and moves one end to a slope, so there are at most 32.
    private static float Bisect(float* x, float* y, int end, int width, int* tally, int low, int high, int target)
    {
        int first = end - width + 1;
        int distances = LagCount(width);
        while (low < high)
        {
            float trial = FromOrdinal(low + (int)(((long)high - low) >> 1));
            int notAbove = 0;
            float largest = float.NegativeInfinity;
            float smallest = float.PositiveInfinity;
            for (int index = 0; index < distances; index++)
            {
                int lag = tally[Lags + index];
                for (int right = first + lag; right <= end; right++)
                {
                    float slope = 0.0f;
                    if (Classify(x, y, right - lag, right, &slope) != Counted)
                        continue;
                    if (slope <= trial)
                    {
                        notAbove++;
                        if (slope > largest)
                            largest = slope;
                    }
                    else if (slope < smallest)
                    {
                        smallest = slope;
                    }
                }
            }

            int distance = notAbove - 1 - target;
            int quarterCapacity = Capacity >> 2;
            if (distance >= -quarterCapacity && distance <= quarterCapacity)
            {
                MathBlockTrace.RecordBranch(121);
                return trial;
            }
            if (notAbove > target)
                high = Ordinal(largest);
            else
                low = Ordinal(smallest);
        }

        return FromOrdinal(low);
    }

    // The floats in order as whole numbers, both zeros 0.
    private static int Ordinal(float value)
    {
        int bits = System.BitConverter.SingleToInt32Bits(value);
        return bits < 0 ? -(bits & int.MaxValue) : bits;
    }

    private static float FromOrdinal(int ordinal) =>
        System.BitConverter.Int32BitsToSingle(ordinal < 0 ? int.MinValue | -ordinal : ordinal);

    // Eight lags spanning roughly 12% to 71% of width, alternating parity so half are odd and half are even at every
    // width >= 10, avoiding resonance on periodic series and bounding total pairs below 5 * width.
    internal static int NextLag(int width, int index, int previous)
    {
        int allLags = width - 1;
        if (allLags <= DistanceCount)
        {
            MathBlockTrace.RecordBranch(119);
            return index + 1;
        }

        System.ReadOnlySpan<int> numerators = stackalloc int[8]
        {
            125, 207, 295, 373, 449, 536, 627, 731
        };
        long numerator = numerators[index];
        int raw = (int)(((width * numerator) + 512L) >> 10);
        int lag = raw > previous ? raw : previous + 1;
        if ((lag & 1) != (index & 1) && lag + 1 < width - (numerators.Length - 1 - index))
            lag++;
        return lag;
    }
}
