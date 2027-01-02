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
    // UGG override: UGG7001
    // Why: windows wider than ExactWidthLimit sample 8 fixed lags spanning roughly 12% to 71% of the window width.
    internal const int DistanceCount = 8;
    // UGG override: UGG7001
    // Why: up to width 9 there are at most 8 lags (at most 36 pairs), so all pairs are evaluated exactly without sampling.
    private const int ExactWidthLimit = 9;

    // UGG override: UGG7001
    // Why: the bracket's size only sets how often a pass collects it again, so it changes speed and no result bit.
    // The distinct slopes a bracket holds: 32 on each side of a pivot after a pass over the window. A move of one row changes
    // at most 16 slopes, so the median stays inside for many rows, and the state stays small enough for a thread's stack.
    private const int Capacity = 64;

    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    // The floats and the ints of one thread's state.
    internal const int FloatState = Capacity + 2;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    internal const int IntState = Capacity + 6 + DistanceCount;

    // Places in the float state after the held slopes.
    private const int Low = Capacity;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    private const int High = Capacity + 1;

    // Places in the int state after the copies: the slopes <= low, the held slopes, the sum of their copies, all slopes of the
    // window, its rows with a value that is not finite, its pairs without a finite difference or slope, and the distances.
    private const int Below = Capacity;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    private const int Held = Capacity + 1;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    private const int Inside = Capacity + 2;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    private const int Slopes = Capacity + 3;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    private const int BadRows = Capacity + 4;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    private const int BadSlopes = Capacity + 5;
    // UGG override: UGG7001
    // Why: a place in the state, whose layout is this list.
    private const int Lags = Capacity + 6;

    // The kinds of a pair.
    internal const int Counted = 0;
    private const int NotCounted = 1;
    internal const int Bad = 2;

    // UGG override: UGG7001
    // Why: the bits of the largest finite IEEE 754 single.
    // The ordinal of the largest finite float.
    private const int LargestOrdinal = 0x7f7fffff;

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

    internal static int LagCount(int width) => width <= ExactWidthLimit ? width - 1 : DistanceCount;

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

            bool full;
            bool top;
            if (collecting)
            {
                int notAbove = Find(pivot, held, count);
                if (notAbove < count && held[notAbove] == pivot)
                    notAbove++;
                top = slope > pivot;
                full = (top ? count - notAbove : notAbove) == Capacity / 2;
            }
            else
            {
                full = count == Capacity;
                // UGG override: UGG7001
                // Why: the median lies in the upper half when twice its place is not below the count.
                top = 2 * (((tally[Slopes] - 1) >> 1) - tally[Below]) < tally[Inside];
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

        // UGG override: UGG3105
        // Why: nothing is passed over: the slopes above the bracket are tally[Slopes] less those below and inside, and the
        // caller takes the slope from tally[Slopes].
        if (slope >= held[High])
            return;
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
        // UGG override: UGG7001
        // Why: the median comes to lie a quarter of the capacity inside the bracket; it changes speed and no result bit.
        if (missing > Capacity / 4)
        {
            int count = tally[Held];
            int low = above && count > 0 ? Ordinal(held[count - 1]) : -LargestOrdinal;
            int high = !above && count > 0 ? Ordinal(held[0]) : LargestOrdinal;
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
            // UGG override: UGG7001
            // Why: the median comes to lie a quarter of the capacity inside the bracket; it changes speed and no result bit.
            if (distance >= -(Capacity / 4) && distance <= Capacity / 4)
                return trial;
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
        if (width <= ExactWidthLimit)
            return index + 1;
        long numerator = LagNumerator(index);
        int raw = (int)(((width * numerator) + 512L) >> 10);
        int lag = raw > previous ? raw : previous + 1;
        if ((lag & 1) != (index & 1) && lag + 1 < width - (DistanceCount - 1 - index))
            lag++;
        return lag;
    }

    private static int LagNumerator(int index)
    {
        if (index == 0)
            return 125;
        // UGG override: UGG7001
        // Why: lag table slot 1 of the 8 fixed distances (207/1024 of window width).
        if (index == 1)
            return 207;
        // UGG override: UGG7001
        // Why: lag table slot 2 of the 8 fixed distances (295/1024 of window width).
        if (index == 2)
            return 295;
        // UGG override: UGG7001
        // Why: lag table slot 3 of the 8 fixed distances (373/1024 of window width).
        if (index == 3)
            return 373;
        // UGG override: UGG7001
        // Why: lag table slot 4 of the 8 fixed distances (449/1024 of window width).
        if (index == 4)
            return 449;
        // UGG override: UGG7001
        // Why: lag table slot 5 of the 8 fixed distances (536/1024 of window width).
        if (index == 5)
            return 536;
        // UGG override: UGG7001
        // Why: lag table slot 6 of the 8 fixed distances (627/1024 of window width).
        if (index == 6)
            return 627;
        return 731;
    }
}
