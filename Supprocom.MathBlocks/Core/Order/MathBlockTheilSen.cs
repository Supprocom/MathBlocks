namespace Supprocom.MathBlocks;

// The Theil-Sen slope of trailing windows, the one route of CoreCLR and the device (window.statistics.theil-sen-slope and its
// masked forms): each pair slope (y[j] - y[i]) / (x[j] - x[i]) over the pairs with x[j] != x[i] is the exact quotient rounded
// once to float, ties to even, and the result is the median of those. A window with a slope that rounds to infinity is invalid.
//
// Each series of a window is held as whole numbers of 2^(E - 51), E the exponent of the window's largest magnitude, taken
// from the float's bits. A float within a factor 2^28 of the largest is exact; a smaller one is rounded to the nearest, ties
// to even. Differences are exact, and every decision is made on whole numbers of up to 128 bits.
//
// The window's rows are kept in the order of their residuals y - b*x at a trial b, with the number K of pairs whose slope b
// passes. A trial is the midpoint between a float f and the next one, with equality passed when f is even, so that b passes
// exactly the slopes that round to f or below. A row enters or leaves in one pass over the order. The slopes of ranks K - 1
// and K are those of neighbours in the order, and re-sorting by insertion at a new b exchanges exactly the pairs passed.
//
// The state carries the float f of the last result, the counts at the two midpoints around it and the order at one of them. A
// row that enters or leaves updates both counts in one pass over the window. While they bracket the wanted rank, f is the
// result and nothing is sorted; this is every row's first step. A search starts only when the rank has left the bracket.
//
// The search is over the floats in their order, from the side on which the rank left: first the neighbouring float that a pair
// has, then secant steps on K or neighbour steps up to step 32, and from there steps that halve the interval between the
// bounds. There are fewer than 2^32 floats, so 32 halvings leave one for any data: StepLimit is 64. Each bound is known with
// the count at its midpoint, so the result comes with its bracket. It is a function of the window alone.
//
// With an even number of pairs the two middle ranks can round to different floats: the bracket is that of the lower one, and
// the upper one is the smallest slope above its upper midpoint, found by one pass over the order held there.
//
// The state is StateWords(width) 64-bit words: the totals, x and y in residual order, the sort's buffer for them, then as
// 32-bit numbers the row numbers, their buffer and the starts of the sort's runs.
internal static unsafe class MathBlockTheilSen
{
    private const int HeaderWords = 9;

    // The 64-bit words of one window's state: the plan and both kernels size it from this.
    internal static long StateWords(long width) => HeaderWords + (4L * width) + (((3L * width) + 2L) / 2L);

    private const int FreeSteps = 32;
    private const int StepLimit = 64;

    // The float ordinal of positive infinity; that of negative infinity is its negation.
    private const int Infinity = 2139095040;

    // A slope rounds to infinity from (2^25 - 1) * 2^103 on. A quotient of whole numbers is at most 2^53, so none does while
    // the exponent of y is less than 75 above that of x.
    private const int OverflowMantissa = 33554431;
    private const int OverflowPower = 103;
    private const int OverflowScale = 75;

    // state[0] is 0 before the first row, or the state holds the window that ended one row earlier. Returns whether the row
    // is computed: every value finite, two distinct x, and a finite median.
    public static bool Row(float* x, float* y, int end, int width, long* state, float* value)
    {
        int first = end - width + 1;
        int largestX = 0;
        int largestY = 0;
        for (int row = first; row <= end; row++)
        {
            int bitsX = System.BitConverter.SingleToInt32Bits(x[row]) & 2147483647;
            int bitsY = System.BitConverter.SingleToInt32Bits(y[row]) & 2147483647;
            largestX = bitsX > largestX ? bitsX : largestX;
            largestY = bitsY > largestY ? bitsY : largestY;
        }
        if (largestX >= 2139095040 || largestY >= 2139095040)
        {
            state[0] = 0L;
            return false;
        }
        int exponentX = (largestX >> 23) - 127;
        int exponentY = (largestY >> 23) - 127;
        long* orderX = state + HeaderWords;
        long* orderY = orderX + width;
        // Two more arrays of x and y are the sort's buffer.
        int* rows = (int*)(orderY + (3 * width));
        // On a new grid the state is kept only if every value that stays is exact on the old grid and on the new one.
        bool keep = state[0] != 0L;
        int oldX = keep ? (int)state[1] : exponentX;
        int oldY = keep ? (int)state[2] : exponentY;
        if (keep && (oldX != exponentX || oldY != exponentY))
        {
            for (int row = first; row < end; row++)
                keep = keep && Exact(x[row], oldX) && Exact(x[row], exponentX) && Exact(y[row], oldY) && Exact(y[row], exponentY);
        }

        int scale = exponentY - exponentX;
        // The result of the last row and whether the order is held below it or above it: ordinals are the same on every grid.
        int bound = keep ? (int)state[5] : 0;
        int bottom = keep ? (int)(state[6] >> 32) : 0;
        float density = keep ? System.BitConverter.Int32BitsToSingle((int)state[6]) : 0.0f;
        // The pairs passed at the midpoint below that result and at the one above it; the order is at one of the two.
        long low = keep ? state[0] - 1L : 0L;
        long high = keep ? state[3] : 0L;
        long passed = bottom != 0 ? low : high;
        long other = bottom != 0 ? high : low;
        long pairs = keep ? state[4] : 0L;
        long infinite = keep ? state[7] : 0L;
        // The most comparisons and moves one sort of this state has taken; no result depends on it.
        long largestSort = keep ? state[8] : 0L;
        int trial = bound - bottom;
        int away = bottom != 0 ? bound : bound - 1;
        long mantissa;
        int power;
        int strict;
        long otherMantissa;
        int otherPower;
        int otherStrict;
        Midpoint(trial, scale, &mantissa, &power, &strict);
        Midpoint(away, scale, &otherMantissa, &otherPower, &otherStrict);
        if (keep)
        {
            int leaving = 0;
            while (leaving < width - 1 && rows[leaving] != end - width)
                leaving++;
            // Counted on the grid the pairs were counted on.
            if (oldY - oldX >= OverflowScale)
                infinite -= Overflows(orderX, orderY, width, leaving, orderX[leaving], orderY[leaving], oldY - oldX);
            long oldMantissa;
            int oldPower;
            int oldStrict;
            Midpoint(away, oldY - oldX, &oldMantissa, &oldPower, &oldStrict);
            other -= Passed(orderX, orderY, width, leaving, orderX[leaving], orderY[leaving], oldMantissa, oldPower, oldStrict);
            Remove(orderX, orderY, rows, width, leaving, &passed, &pairs);
            if (oldX != exponentX || oldY != exponentY)
            {
                // The order and the counts stay: the same slopes and the same midpoints in the new units.
                Rescale(orderX, width - 1, oldX - exponentX);
                Rescale(orderY, width - 1, oldY - exponentY);
            }
            long enteringX = Units(x[end], exponentX);
            long enteringY = Units(y[end], exponentY);
            if (scale >= OverflowScale)
                infinite += Overflows(orderX, orderY, width - 1, width - 1, enteringX, enteringY, scale);
            other += Passed(orderX, orderY, width - 1, width - 1, enteringX, enteringY, otherMantissa, otherPower, otherStrict);
            Insert(orderX, orderY, rows, width - 1, enteringX, enteringY, end, mantissa, power, strict, &passed, &pairs);
        }
        else
        {
            for (int size = 0; size < width; size++)
            {
                long enteringX = Units(x[first + size], exponentX);
                long enteringY = Units(y[first + size], exponentY);
                if (scale >= OverflowScale)
                    infinite += Overflows(orderX, orderY, size, size, enteringX, enteringY, scale);
                other += Passed(orderX, orderY, size, size, enteringX, enteringY, otherMantissa, otherPower, otherStrict);
                Insert(orderX, orderY, rows, size, enteringX, enteringY, first + size, mantissa, power, strict, &passed, &pairs);
            }
        }
        // No pair overflows on a grid that rules it out, so none is left from an earlier grid.
        if (scale < OverflowScale)
            infinite = 0L;
        low = bottom != 0 ? passed : other;
        high = bottom != 0 ? other : passed;
        state[1] = exponentX;
        state[2] = exponentY;

        bool computed = false;
        if (pairs > 0L && infinite == 0L)
        {
            long lowerRank = (pairs - 1L) / 2L;
            long upperRank = pairs / 2L;
            computed = keep && low <= lowerRank && lowerRank < high;
            if (!computed)
            {
                if (keep)
                {
                    // To the midpoint on the side the rank left, where the neighbouring slope beyond it is in the order.
                    int side = high <= lowerRank ? bound : bound - 1;
                    if (side != trial)
                    {
                        bool rising = side > trial;
                        trial = side;
                        Midpoint(trial, scale, &mantissa, &power, &strict);
                        long work = Sort(orderX, orderY, rows, width, mantissa, power, strict, rising, &passed);
                        largestSort = work > largestSort ? work : largestSort;
                    }
                }
                // The ordinals of floats at most and at least the wanted one, and the pairs passed just below and at them.
                int lower = -Infinity;
                int upper = Infinity;
                long lowerPassed = 0L;
                long upperPassed = pairs;
                float previous = 0.0f;
                long previousPassed = -1L;
                for (int step = 0; step < StepLimit; step++)
                {
                    long belowRise;
                    long belowRun;
                    long aboveRise;
                    long aboveRun;
                    Neighbours(orderX, orderY, width, &belowRise, &belowRun, &aboveRise, &aboveRun);
                    bool up = passed <= lowerRank;
                    // No slope lies between the trial and its neighbour, so the count holds up to the neighbour's float.
                    if (up)
                    {
                        lower = Ordinal(Nearest(aboveRise, aboveRun, scale));
                        lowerPassed = passed;
                    }
                    else
                    {
                        upper = Ordinal(Nearest(belowRise, belowRun, scale));
                        upperPassed = passed;
                    }
                    if (lower >= upper)
                    {
                        bound = lower;
                        bottom = up ? 1 : 0;
                        trial = bound - bottom;
                        low = lowerPassed;
                        high = upperPassed;
                        computed = true;
                        break;
                    }

                    // The next trial: a secant step in float only chooses where to look, and decides nothing.
                    float current = Float(trial);
                    if (previousPassed >= 0L && (passed - previousPassed >= 8L || previousPassed - passed >= 8L) && current != previous)
                    {
                        float slopeDensity = (passed - previousPassed) / (current - previous);
                        if (slopeDensity > 0.0f && slopeDensity < float.PositiveInfinity)
                            density = slopeDensity;
                    }
                    previous = current;
                    previousPassed = passed;
                    long missing = lowerRank + 1L - passed;
                    // The neighbour step: through the next slope above, or all slopes that round below the next one under.
                    int next = up ? lower : upper - 1;
                    if (step > 0 && (missing > 4L || missing < -4L) && density > 0.0f)
                    {
                        float guess = current + missing / density;
                        int ordinal = Ordinal(guess);
                        // Taken only between the bounds, so that the step passes a new slope.
                        if (ordinal >= lower && ordinal < upper)
                            next = ordinal;
                    }
                    if (step >= FreeSteps)
                        next = (int)(lower + (((long)upper - lower) >> 1));
                    if (density == 0.0f)
                        density = pairs / (1.0f + System.MathF.Abs(Float(next)));
                    bool raised = next > trial;
                    trial = next;
                    Midpoint(trial, scale, &mantissa, &power, &strict);
                    long sorted = Sort(orderX, orderY, rows, width, mantissa, power, strict, raised, &passed);
                    largestSort = sorted > largestSort ? sorted : largestSort;
                }
            }
            float lowerValue = Float(bound);
            float upperValue = lowerValue;
            if ((pairs & 1L) == 0L && high == upperRank)
            {
                if (bottom != 0)
                {
                    bottom = 0;
                    trial = bound;
                    Midpoint(trial, scale, &mantissa, &power, &strict);
                    long moved = Sort(orderX, orderY, rows, width, mantissa, power, strict, true, &passed);
                    largestSort = moved > largestSort ? moved : largestSort;
                }
                long belowRise;
                long belowRun;
                long aboveRise;
                long aboveRun;
                Neighbours(orderX, orderY, width, &belowRise, &belowRun, &aboveRise, &aboveRun);
                upperValue = Nearest(aboveRise, aboveRun, scale);
            }
            *value = (pairs & 1L) != 0L ? lowerValue + 0.0f : lowerValue * 0.5f + upperValue * 0.5f + 0.0f;
        }
        state[0] = low + 1L;
        state[3] = high;
        state[4] = pairs;
        state[5] = bound;
        state[6] = ((long)bottom << 32) | (System.BitConverter.SingleToInt32Bits(density) & 4294967295L);
        state[7] = infinite;
        state[8] = largestSort;
        return computed && float.IsFinite(*value);
    }

    // The value in whole units of 2^(exponent - 51), rounded to the nearest, ties to even.
    private static long Units(float value, int exponent)
    {
        int bits = System.BitConverter.SingleToInt32Bits(value);
        int field = (bits >> 23) & 255;
        long mantissa = (bits & 8388607) | (field != 0 ? 8388608 : 0);
        int shift = (field != 0 ? field - 127 : -126) - exponent + 28;
        if (shift >= 0)
            mantissa <<= shift;
        else if (shift < -25)
            mantissa = 0L;
        else
        {
            long whole = mantissa >> -shift;
            long rest = mantissa & ((1L << -shift) - 1L);
            long half = 1L << (-shift - 1);
            mantissa = rest > half || (rest == half && (whole & 1L) != 0L) ? whole + 1L : whole;
        }
        return bits < 0 ? -mantissa : mantissa;
    }

    // Whether the value is a whole number of units of 2^(exponent - 51).
    private static bool Exact(float value, int exponent)
    {
        int bits = System.BitConverter.SingleToInt32Bits(value);
        int field = (bits >> 23) & 255;
        long mantissa = (bits & 8388607) | (field != 0 ? 8388608 : 0);
        int shift = (field != 0 ? field - 127 : -126) - exponent + 28;
        if (shift >= 0 || mantissa == 0L)
            return true;
        return shift >= -23 && (mantissa & ((1L << -shift) - 1L)) == 0L;
    }

    private static void Rescale(long* values, int count, int shift)
    {
        for (int index = 0; index < count; index++)
            values[index] = shift >= 0 ? values[index] << shift : values[index] >> -shift;
    }

    private static int Length(ulong value)
    {
        int length = 0;
        if (value >= 4294967296UL) { value >>= 32; length += 32; }
        if (value >= 65536UL) { value >>= 16; length += 16; }
        if (value >= 256UL) { value >>= 8; length += 8; }
        if (value >= 16UL) { value >>= 4; length += 4; }
        if (value >= 4UL) { value >>= 2; length += 2; }
        if (value >= 2UL) { value >>= 1; length += 1; }
        return length + (int)value;
    }

    // The 128-bit product of two numbers below 2^54.
    private static void Multiply(ulong left, ulong right, ulong* high, ulong* low)
    {
        ulong leftLow = left & 4294967295UL;
        ulong leftHigh = left >> 32;
        ulong rightLow = right & 4294967295UL;
        ulong rightHigh = right >> 32;
        ulong bottom = leftLow * rightLow;
        ulong middle = leftHigh * rightLow + leftLow * rightHigh;
        ulong sum = bottom + (middle << 32);
        *low = sum;
        *high = leftHigh * rightHigh + (middle >> 32) + (sum < bottom ? 1UL : 0UL);
    }

    // The sign of rise / run - other / divisor, for run and divisor above 0, every magnitude at most 2^53.
    private static int Compare(long rise, long run, long other, long divisor)
    {
        int leftSign = rise > 0L ? 1 : (rise < 0L ? -1 : 0);
        int rightSign = other > 0L ? 1 : (other < 0L ? -1 : 0);
        if (leftSign != rightSign)
            return leftSign > rightSign ? 1 : -1;
        ulong leftHigh;
        ulong leftLow;
        ulong rightHigh;
        ulong rightLow;
        Multiply((ulong)(rise < 0L ? -rise : rise), (ulong)divisor, &leftHigh, &leftLow);
        Multiply((ulong)(other < 0L ? -other : other), (ulong)run, &rightHigh, &rightLow);
        int order = leftHigh != rightHigh ? (leftHigh > rightHigh ? 1 : -1) : (leftLow != rightLow ? (leftLow > rightLow ? 1 : -1) : 0);
        return leftSign * order;
    }

    // The sign of rise / run - mantissa * 2^power, for run above 0 and a mantissa that is not 0 and below 2^26.
    private static int Against(long rise, long run, long mantissa, int power)
    {
        int rightSign = mantissa > 0L ? 1 : -1;
        int leftSign = rise > 0L ? 1 : (rise < 0L ? -1 : 0);
        if (leftSign != rightSign)
            return -rightSign;
        ulong left = (ulong)(rise < 0L ? -rise : rise);
        ulong factor = (ulong)(mantissa < 0L ? -mantissa : mantissa);
        ulong bottom = ((ulong)run & 4294967295UL) * factor;
        ulong middle = ((ulong)run >> 32) * factor;
        ulong low = bottom + (middle << 32);
        ulong high = (middle >> 32) + (low < bottom ? 1UL : 0UL);
        int leftLength = Length(left);
        int rightLength = (high != 0UL ? 64 + Length(high) : Length(low)) + power;
        int order = 0;
        if (leftLength != rightLength)
            order = leftLength > rightLength ? 1 : -1;
        else if (power >= 0)
        {
            // The product has at most as many bits as the rise here, so it moves up within 64.
            ulong right = low << power;
            order = left > right ? 1 : (left < right ? -1 : 0);
        }
        else
        {
            ulong leftHigh = 0UL;
            ulong leftLow = left;
            Shift(&leftHigh, &leftLow, -power);
            order = leftHigh != high ? (leftHigh > high ? 1 : -1) : (leftLow != low ? (leftLow > low ? 1 : -1) : 0);
        }
        return leftSign * order;
    }

    // A shift up by 1 .. 127 places.
    private static void Shift(ulong* high, ulong* low, int places)
    {
        if (places >= 64)
        {
            *high = *low << (places - 64);
            *low = 0UL;
        }
        else
        {
            *high = (*high << places) | (*low >> (64 - places));
            *low <<= places;
        }
    }

    // The first length bits of rise / run for rise and run above 0: quotient * 2^power <= rise / run, equal unless inexact.
    private static ulong Divide(ulong rise, ulong run, int length, int* power, bool* inexact)
    {
        ulong quotient = rise / run;
        ulong rest = rise % run;
        int place = 0;
        bool lost = false;
        int have = Length(quotient);
        while (have < length)
        {
            // rest < run <= 2^53, so ten more places fit 64 bits.
            int places = quotient == 0UL ? 10 : (length - have < 10 ? length - have : 10);
            rest <<= places;
            quotient = (quotient << places) | (rest / run);
            rest %= run;
            place -= places;
            have = Length(quotient);
        }
        if (have > length)
        {
            lost = (quotient & ((1UL << (have - length)) - 1UL)) != 0UL;
            quotient >>= have - length;
            place += have - length;
        }
        *power = place;
        *inexact = lost || rest != 0UL;
        return quotient;
    }

    // rise / run * 2^scale rounded to the nearest float, ties to even.
    private static float Nearest(long rise, long run, int scale)
    {
        if (rise == 0L)
            return 0.0f;
        int power;
        bool inexact;
        ulong quotient = Divide((ulong)(rise < 0L ? -rise : rise), (ulong)run, 26, &power, &inexact);
        int leading = power + scale + 25;
        int bits = 2139095040;
        if (leading < 128)
        {
            int drop = leading >= -126 ? 2 : 2 - 126 - leading;
            ulong mantissa = 0UL;
            if (drop <= 27)
            {
                mantissa = quotient >> drop;
                ulong rest = quotient & ((1UL << drop) - 1UL);
                ulong half = 1UL << (drop - 1);
                if (rest > half || (rest == half && (inexact || (mantissa & 1UL) != 0UL)))
                    mantissa++;
            }
            bits = leading >= -126 ? ((leading + 127) << 23) + ((int)mantissa - 8388608) : (int)mantissa;
        }
        if (rise < 0L)
            bits |= -2147483647 - 1;
        return System.BitConverter.Int32BitsToSingle(bits);
    }

    // The floats in their order as whole numbers, both zeros 0.
    private static int Ordinal(float value)
    {
        int bits = System.BitConverter.SingleToInt32Bits(value);
        return bits >= 0 ? bits : -(bits & 2147483647);
    }

    private static float Float(int ordinal)
    {
        return System.BitConverter.Int32BitsToSingle(ordinal >= 0 ? ordinal : -ordinal | (-2147483647 - 1));
    }

    // The trial above the float of an ordinal below that of infinity, in grid units: mantissa * 2^power is the midpoint to the
    // next float (above the largest finite one, the point from which a quotient rounds to infinity), and a slope on the
    // midpoint is passed when the float below it is even, as it is then what the slope rounds to.
    private static void Midpoint(int ordinal, int scale, long* mantissa, int* power, int* strict)
    {
        int magnitude = ordinal >= 0 ? ordinal : -ordinal - 1;
        int field = magnitude >> 23;
        long whole = (magnitude & 8388607) | (field != 0 ? 8388608 : 0);
        long odd = 2L * whole + 1L;
        *mantissa = ordinal >= 0 ? odd : -odd;
        *power = (field != 0 ? field : 1) - 151 - scale;
        *strict = ordinal & 1;
    }

    // The pairs of the row (x, y) with the size rows of the order, but the one at skip, that the midpoint passes.
    private static long Passed(long* orderX, long* orderY, int size, int skip, long x, long y, long mantissa, int power, int strict)
    {
        long count = 0L;
        for (int place = 0; place < size; place++)
        {
            long run = orderX[place] - x;
            long rise = orderY[place] - y;
            if (place != skip && run != 0L &&
                Against(run < 0L ? -rise : rise, run < 0L ? -run : run, mantissa, power) < 1 - strict)
                count++;
        }
        return count;
    }

    // The pairs of the row (x, y) with the size rows of the order, but the one at skip, whose slope rounds to infinity.
    private static long Overflows(long* orderX, long* orderY, int size, int skip, long x, long y, int scale)
    {
        long count = 0L;
        for (int place = 0; place < size; place++)
        {
            long run = orderX[place] - x;
            long rise = orderY[place] - y;
            if (place != skip && run != 0L &&
                Against(rise < 0L ? -rise : rise, run < 0L ? -run : run, OverflowMantissa, OverflowPower - scale) >= 0)
                count++;
        }
        return count;
    }

    // Whether row i comes before row j in the order at the trial: by residual, then the larger x if the trial passes their
    // slope and the smaller if not, then for equal x by y and the row number.
    private static bool Before(long xi, long yi, int rowI, long xj, long yj, int rowJ, long mantissa, int power, int strict)
    {
        long run = xj - xi;
        long rise = yj - yi;
        if (run > 0L)
            return Against(rise, run, mantissa, power) >= 1 - strict;
        if (run < 0L)
            return Against(-rise, -run, mantissa, power) < 1 - strict;
        return rise != 0L ? rise > 0L : rowI < rowJ;
    }

    // Adds a row to the size rows of the order. A pair counts in passed when its larger x comes first.
    private static void Insert(long* orderX, long* orderY, int* rows, int size, long x, long y, int row,
        long mantissa, int power, int strict, long* passed, long* pairs)
    {
        int low = 0;
        int high = size;
        while (low < high)
        {
            int middle = low + ((high - low) >> 1);
            if (Before(orderX[middle], orderY[middle], rows[middle], x, y, row, mantissa, power, strict))
                low = middle + 1;
            else
                high = middle;
        }
        for (int place = 0; place < low; place++)
        {
            if (orderX[place] > x)
                *passed += 1L;
            if (orderX[place] != x)
                *pairs += 1L;
        }
        for (int place = size; place > low; place--)
        {
            long movedX = orderX[place - 1];
            orderX[place] = movedX;
            orderY[place] = orderY[place - 1];
            rows[place] = rows[place - 1];
            if (movedX < x)
                *passed += 1L;
            if (movedX != x)
                *pairs += 1L;
        }
        orderX[low] = x;
        orderY[low] = y;
        rows[low] = row;
    }

    private static void Remove(long* orderX, long* orderY, int* rows, int width, int position, long* passed, long* pairs)
    {
        long x = orderX[position];
        for (int place = 0; place < position; place++)
        {
            if (orderX[place] > x)
                *passed -= 1L;
            if (orderX[place] != x)
                *pairs -= 1L;
        }
        for (int place = position + 1; place < width; place++)
        {
            long movedX = orderX[place];
            if (movedX < x)
                *passed -= 1L;
            if (movedX != x)
                *pairs -= 1L;
            orderX[place - 1] = movedX;
            orderY[place - 1] = orderY[place];
            rows[place - 1] = rows[place];
        }
    }

    // The largest slope the trial passes and the smallest it does not, each the slope of two neighbours in the order.
    private static void Neighbours(long* orderX, long* orderY, int width, long* belowRise, long* belowRun, long* aboveRise, long* aboveRun)
    {
        long largestRise = 0L;
        long largestRun = 0L;
        long smallestRise = 0L;
        long smallestRun = 0L;
        for (int place = 0; place + 1 < width; place++)
        {
            long run = orderX[place + 1] - orderX[place];
            if (run > 0L)
            {
                long rise = orderY[place + 1] - orderY[place];
                if (smallestRun == 0L || Compare(rise, run, smallestRise, smallestRun) < 0)
                {
                    smallestRise = rise;
                    smallestRun = run;
                }
            }
            else if (run < 0L)
            {
                long rise = orderY[place] - orderY[place + 1];
                if (largestRun == 0L || Compare(rise, -run, largestRise, largestRun) > 0)
                {
                    largestRise = rise;
                    largestRun = -run;
                }
            }
        }
        *belowRise = largestRise;
        *belowRun = largestRun;
        *aboveRise = smallestRise;
        *aboveRun = smallestRun;
    }

    // Orders the rows at a new trial by a merge sort that starts from the runs already there: one pass finds the ascending
    // runs under the trial, and neighbouring runs are merged until one is left. Before a merge the rows of either run that are
    // already in place are skipped, found by galloping from the boundary between the two, and only the rest of the left run is
    // copied out. Every crossed pair is passed where the trial rises and no longer passed where it falls, so the count moves by
    // the number of crossed pairs. Returns the comparisons plus the moves of rows: below width where nothing crosses, and at
    // most a few times width * ceil(log2(runs)) for any data.
    private static long Sort(long* orderX, long* orderY, int* rows, int width,
        long mantissa, int power, int strict, bool rising, long* passed)
    {
        long* spareX = orderY + width;
        long* spareY = spareX + width;
        int* spareRows = rows + width;
        // Where each run starts, and width after the last one.
        int* starts = spareRows + width;
        int runs = 0;
        starts[0] = 0;
        long work = width - 1;
        for (int place = 1; place < width; place++)
        {
            if (Before(orderX[place], orderY[place], rows[place], orderX[place - 1], orderY[place - 1], rows[place - 1],
                mantissa, power, strict))
            {
                runs++;
                starts[runs] = place;
            }
        }
        runs++;
        starts[runs] = width;

        long crossed = 0L;
        while (runs > 1)
        {
            int merged = 0;
            for (int run = 0; run + 1 < runs; run += 2)
            {
                int left = starts[run];
                int middle = starts[run + 1];
                int right = starts[run + 2];
                // The first row of the left run that comes after the first of the right one.
                long x = orderX[middle];
                long y = orderY[middle];
                int row = rows[middle];
                int low = left;
                int high = middle;
                int reach = 1;
                int probe = middle - 1;
                while (probe >= left)
                {
                    work++;
                    if (!Before(x, y, row, orderX[probe], orderY[probe], rows[probe], mantissa, power, strict))
                    {
                        low = probe + 1;
                        break;
                    }
                    high = probe;
                    probe -= reach;
                    reach += reach;
                }
                while (low < high)
                {
                    int half = low + ((high - low) >> 1);
                    work++;
                    if (Before(x, y, row, orderX[half], orderY[half], rows[half], mantissa, power, strict))
                        high = half;
                    else
                        low = half + 1;
                }
                merged++;
                if (low < middle)
                {
                    // The first row of the right run that does not come before the last of the left one.
                    x = orderX[middle - 1];
                    y = orderY[middle - 1];
                    row = rows[middle - 1];
                    int from = middle;
                    int end = right;
                    reach = 1;
                    probe = middle;
                    while (probe < right)
                    {
                        work++;
                        if (!Before(orderX[probe], orderY[probe], rows[probe], x, y, row, mantissa, power, strict))
                        {
                            end = probe;
                            break;
                        }
                        from = probe + 1;
                        probe += reach;
                        reach += reach;
                    }
                    while (from < end)
                    {
                        int half = from + ((end - from) >> 1);
                        work++;
                        if (!Before(orderX[half], orderY[half], rows[half], x, y, row, mantissa, power, strict))
                            end = half;
                        else
                            from = half + 1;
                    }

                    int kept = middle - low;
                    for (int index = 0; index < kept; index++)
                    {
                        spareX[index] = orderX[low + index];
                        spareY[index] = orderY[low + index];
                        spareRows[index] = rows[low + index];
                    }
                    work += kept;
                    int taken = 0;
                    int other = middle;
                    int target = low;
                    while (taken < kept)
                    {
                        bool fromRight = false;
                        if (other < from)
                        {
                            work++;
                            fromRight = Before(orderX[other], orderY[other], rows[other],
                                spareX[taken], spareY[taken], spareRows[taken], mantissa, power, strict);
                        }
                        if (fromRight)
                        {
                            crossed += kept - taken;
                            orderX[target] = orderX[other];
                            orderY[target] = orderY[other];
                            rows[target] = rows[other];
                            other++;
                        }
                        else
                        {
                            orderX[target] = spareX[taken];
                            orderY[target] = spareY[taken];
                            rows[target] = spareRows[taken];
                            taken++;
                        }
                        target++;
                        work++;
                    }
                }
                // Read before written: run + 2 is never below merged.
                starts[merged] = right;
            }
            if ((runs & 1) != 0)
            {
                merged++;
                starts[merged] = width;
            }
            runs = merged;
        }
        *passed += rising ? crossed : -crossed;
        return work;
    }
}
