namespace Supprocom.MathBlocks;

// The Theil-Sen slope of trailing windows, the one route of CoreCLR and the device (window.statistics.theil-sen-slope and its
// masked forms): the exact median of the pair slopes (y[j] - y[i]) / (x[j] - x[i]) over the pairs with x[j] != x[i].
//
// Each series of a window is held as whole numbers of 2^(E - 51), E the exponent of the window's largest magnitude, taken
// from the float's bits. A float within a factor 2^28 of the largest is exact; a smaller one is rounded to the nearest, ties
// to even. Differences are exact, and every decision is made on whole numbers of up to 128 bits: no decision rounds.
//
// The window's rows are kept in the order of their residuals y - b*x at the current trial slope b, with the number K of pairs
// that b passes (slope <= b, or slope < b for a strict trial). A row enters or leaves in one pass over the order. b then moves
// to the median: the slopes of ranks K - 1 and K are those of neighbours in the order, and re-sorting by insertion at a new b
// exchanges exactly the pairs passed. A trial is a slope itself, taken from two neighbours, or a number mantissa * 2^k. The
// steps are secant steps on K, and after FreeSteps every second one halves the interval between the bounds over the bit
// patterns of b. Every step passes at least one more pair's slope, so the loop ends; the halvings end it within
// FreeSteps + 130 steps unless slopes are too close for any pattern to lie between them, and those are walked one by one.
// The one rounding is that of the result, to float. The result is a function of the window alone.
//
// The state is 8 + 2*width + (width + 1) / 2 64-bit words: the totals, then x and y in residual order, then their row numbers.
internal static unsafe class MathBlockTheilSen
{
    private const int FreeSteps = 8;

    // 64 halvings of the bit patterns, one every second step, and two steps to spare.
    private const int HalvingSteps = 130;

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
        long* orderX = state + 8;
        long* orderY = orderX + width;
        int* rows = (int*)(orderY + width);
        // On a new grid the state is kept only if every value that stays is exact on the old grid and on the new one.
        bool keep = state[0] == 1L;
        int oldX = keep ? (int)state[1] : exponentX;
        int oldY = keep ? (int)state[2] : exponentY;
        if (keep && (oldX != exponentX || oldY != exponentY))
        {
            for (int row = first; row < end; row++)
                keep = keep && Exact(x[row], oldX) && Exact(x[row], exponentX) && Exact(y[row], oldY) && Exact(y[row], exponentY);
        }

        // The trial is numerator / denominator * 2^power in whole grid units of y per grid unit of x.
        long numerator = keep ? state[5] : 0L;
        long denominator = keep ? state[6] : 1L;
        long packed = keep ? state[7] : 0L;
        int power = keep ? (int)((packed >> 32) & 65535L) - 32768 : 0;
        int strict = keep ? (int)((packed >> 48) & 1L) : 0;
        float density = keep ? System.BitConverter.Int32BitsToSingle((int)packed) : 0.0f;
        long passed = keep ? state[3] : 0L;
        long pairs = keep ? state[4] : 0L;
        if (keep)
        {
            Remove(orderX, orderY, rows, width, end - width, &passed, &pairs);
            if (oldX != exponentX || oldY != exponentY)
            {
                // The order and the count stay: the same slopes and the same trial in the new units.
                Rescale(orderX, width - 1, oldX - exponentX);
                Rescale(orderY, width - 1, oldY - exponentY);
                power += (oldY - oldX) - (exponentY - exponentX);
            }
            Insert(orderX, orderY, rows, width - 1, Units(x[end], exponentX), Units(y[end], exponentY), end,
                numerator, denominator, power, strict, &passed, &pairs);
        }
        else
        {
            for (int size = 0; size < width; size++)
                Insert(orderX, orderY, rows, size, Units(x[first + size], exponentX), Units(y[first + size], exponentY), first + size,
                    numerator, denominator, power, strict, &passed, &pairs);
        }
        state[0] = 1L;
        state[1] = exponentX;
        state[2] = exponentY;

        bool computed = false;
        if (pairs > 0L)
        {
            long lowerRank = (pairs - 1L) / 2L;
            long upperRank = pairs / 2L;
            // The bounds are slopes of pairs: lower is at most the wanted slope, upper at least.
            long lowerRise = 0L;
            long lowerRun = 0L;
            long upperRise = 0L;
            long upperRun = 0L;
            float previous = 0.0f;
            long previousPassed = -1L;
            long limit = FreeSteps + HalvingSteps + pairs;
            for (long step = 0L; step < limit; step++)
            {
                long belowRise;
                long belowRun;
                long aboveRise;
                long aboveRun;
                Neighbours(orderX, orderY, width, &belowRise, &belowRun, &aboveRise, &aboveRun);
                // below is the slope of rank passed - 1 and above the slope of rank passed; a run of 0 is none.
                if ((pairs & 1L) != 0L && (passed == lowerRank + 1L || passed == lowerRank))
                {
                    *value = passed == lowerRank
                        ? Nearest(aboveRise, aboveRun, exponentY - exponentX)
                        : Nearest(belowRise, belowRun, exponentY - exponentX);
                    computed = true;
                    break;
                }
                if ((pairs & 1L) == 0L && passed == upperRank)
                {
                    *value = Nearest(belowRise, belowRun, exponentY - exponentX) * 0.5f +
                        Nearest(aboveRise, aboveRun, exponentY - exponentX) * 0.5f;
                    computed = true;
                    break;
                }
                bool up = passed <= lowerRank;
                if (up)
                {
                    lowerRise = aboveRise;
                    lowerRun = aboveRun;
                }
                else
                {
                    upperRise = belowRise;
                    upperRun = belowRun;
                }
                // Tied slopes: the count jumps over the wanted ranks, and both bounds are then that slope.
                if (lowerRun > 0L && upperRun > 0L && Compare(lowerRise, lowerRun, upperRise, upperRun, 0) >= 0)
                {
                    *value = Nearest(lowerRise, lowerRun, exponentY - exponentX);
                    computed = true;
                    break;
                }

                // The next trial: secant steps in float only choose where to look, and decide nothing.
                float current = Approximate(numerator, denominator, power);
                if (previousPassed >= 0L && (passed - previousPassed >= 8L || previousPassed - passed >= 8L) && current != previous)
                {
                    float slopeDensity = (passed - previousPassed) / (current - previous);
                    if (slopeDensity > 0.0f && slopeDensity < float.PositiveInfinity)
                        density = slopeDensity;
                }
                previous = current;
                previousPassed = passed;
                long missing = ((pairs & 1L) != 0L ? lowerRank + 1L : upperRank) - passed;
                // The neighbour step: the next slope above, or all pairs strictly below the next slope under.
                long nextNumerator = up ? aboveRise : belowRise;
                long nextDenominator = up ? aboveRun : belowRun;
                int nextPower = 0;
                int nextStrict = up ? 0 : 1;
                bool halve = step >= FreeSteps && ((step - FreeSteps) & 1L) == 0L;
                if (!halve && (missing > 4L || missing < -4L) && density > 0.0f)
                {
                    float guess = current + missing / density;
                    int guessBits = System.BitConverter.SingleToInt32Bits(guess);
                    if ((guessBits & 2139095040) != 2139095040)
                    {
                        long mantissa = (guessBits & 8388607) | ((guessBits & 2139095040) != 0 ? 8388608 : 0);
                        long signedMantissa = guessBits < 0 ? -mantissa : mantissa;
                        int guessPower = ((guessBits >> 23) & 255) - 150 + ((guessBits & 2139095040) != 0 ? 0 : 1);
                        // Taken only between the bounds, so that the step passes a new slope.
                        if ((lowerRun == 0L || Compare(lowerRise, lowerRun, signedMantissa, 1L, guessPower) <= 0) &&
                            (upperRun == 0L || Compare(upperRise, upperRun, signedMantissa, 1L, guessPower) > 0))
                        {
                            nextNumerator = signedMantissa;
                            nextDenominator = 1L;
                            nextPower = guessPower;
                            nextStrict = 0;
                        }
                    }
                }
                if (halve)
                {
                    // The bit patterns from the first at or above lower to the last below upper.
                    long low = lowerRun > 0L ? Ceiling(lowerRise, lowerRun) : -4877398396442247168L;
                    long high = (upperRun > 0L ? Ceiling(upperRise, upperRun) : 4877398396442247168L) - 1L;
                    if (low <= high)
                    {
                        long middle = low + ((high - low) >> 1);
                        long magnitude = middle < 0L ? -middle : middle;
                        long mantissa = (magnitude & 4503599627370495L) | (magnitude >= 4503599627370496L ? 4503599627370496L : 0L);
                        nextNumerator = middle < 0L ? -mantissa : mantissa;
                        nextDenominator = 1L;
                        nextPower = magnitude >= 4503599627370496L ? (int)(magnitude >> 52) - 1075 : -1074;
                        nextStrict = 0;
                    }
                }
                if (density == 0.0f)
                    density = pairs / (1.0f + System.MathF.Abs(Approximate(nextNumerator, nextDenominator, nextPower)));
                numerator = nextNumerator;
                denominator = nextDenominator;
                power = nextPower;
                strict = nextStrict;
                Sort(orderX, orderY, rows, width, numerator, denominator, power, strict, &passed);
            }
        }
        state[3] = passed;
        state[4] = pairs;
        state[5] = numerator;
        state[6] = denominator;
        state[7] = (long)(uint)System.BitConverter.SingleToInt32Bits(density) | ((long)(power + 32768) << 32) | ((long)strict << 48);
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

    // The sign of rise / run - other / divisor * 2^power, for run and divisor above 0, every magnitude at most 2^53.
    private static int Compare(long rise, long run, long other, long divisor, int power)
    {
        int leftSign = rise > 0L ? 1 : (rise < 0L ? -1 : 0);
        int rightSign = other > 0L ? 1 : (other < 0L ? -1 : 0);
        if (leftSign != rightSign)
            return leftSign > rightSign ? 1 : -1;
        if (leftSign == 0)
            return 0;
        ulong leftHigh;
        ulong leftLow;
        ulong rightHigh;
        ulong rightLow;
        Multiply((ulong)(rise < 0L ? -rise : rise), (ulong)divisor, &leftHigh, &leftLow);
        Multiply((ulong)(other < 0L ? -other : other), (ulong)run, &rightHigh, &rightLow);
        int leftLength = leftHigh != 0UL ? 64 + Length(leftHigh) : Length(leftLow);
        int rightLength = (rightHigh != 0UL ? 64 + Length(rightHigh) : Length(rightLow)) + power;
        int order = 0;
        if (leftLength != rightLength)
            order = leftLength > rightLength ? 1 : -1;
        else
        {
            // Equal lengths: the shorter product moves up to the other's place, which stays below 128 bits.
            if (power > 0)
                Shift(&rightHigh, &rightLow, power);
            else if (power < 0)
                Shift(&leftHigh, &leftLow, -power);
            if (leftHigh != rightHigh)
                order = leftHigh > rightHigh ? 1 : -1;
            else if (leftLow != rightLow)
                order = leftLow > rightLow ? 1 : -1;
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

    // The bit pattern, counted in order with both zeros 0, of the smallest mantissa * 2^k of 53 bits at or above rise / run.
    private static long Ceiling(long rise, long run)
    {
        if (rise == 0L)
            return 0L;
        int power;
        bool inexact;
        ulong quotient = Divide((ulong)(rise < 0L ? -rise : rise), (ulong)run, 53, &power, &inexact);
        if (rise > 0L && inexact)
            quotient++;
        // A quotient of 2^53 carries into the exponent by the addition.
        long pattern = ((long)(power + 52 + 1023) << 52) + ((long)quotient - 4503599627370496L);
        return rise < 0L ? -pattern : pattern;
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

    private static float PowerOfTwo(int exponent)
    {
        return System.BitConverter.Int32BitsToSingle((exponent + 127) << 23);
    }

    // About numerator / denominator * 2^power, to choose a next trial only.
    private static float Approximate(long numerator, long denominator, int power)
    {
        float ratio = (float)numerator / (float)denominator;
        int first = power < -126 ? -126 : (power > 127 ? 127 : power);
        int second = power - first;
        second = second < -126 ? -126 : (second > 127 ? 127 : second);
        return ratio * PowerOfTwo(first) * PowerOfTwo(second);
    }

    // Whether the trial passes the slope rise / run, run above 0.
    private static bool Passes(long rise, long run, long numerator, long denominator, int power, int strict)
    {
        return Compare(rise, run, numerator, denominator, power) < 1 - strict;
    }

    // Whether row i comes before row j in the order at the trial: by residual, then the larger x if the trial passes their
    // slope and the smaller if not, then for equal x by y and the row number.
    private static bool Before(long xi, long yi, int rowI, long xj, long yj, int rowJ, long numerator, long denominator, int power, int strict)
    {
        long run = xj - xi;
        long rise = yj - yi;
        if (run > 0L)
            return !Passes(rise, run, numerator, denominator, power, strict);
        if (run < 0L)
            return Passes(-rise, -run, numerator, denominator, power, strict);
        return rise != 0L ? rise > 0L : rowI < rowJ;
    }

    // Adds a row to the size rows of the order. A pair counts in passed when its larger x comes first.
    private static void Insert(long* orderX, long* orderY, int* rows, int size, long x, long y, int row,
        long numerator, long denominator, int power, int strict, long* passed, long* pairs)
    {
        int low = 0;
        int high = size;
        while (low < high)
        {
            int middle = low + ((high - low) >> 1);
            if (Before(orderX[middle], orderY[middle], rows[middle], x, y, row, numerator, denominator, power, strict))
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

    private static void Remove(long* orderX, long* orderY, int* rows, int width, int row, long* passed, long* pairs)
    {
        int position = 0;
        while (position < width - 1 && rows[position] != row)
            position++;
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
                if (smallestRun == 0L || Compare(rise, run, smallestRise, smallestRun, 0) < 0)
                {
                    smallestRise = rise;
                    smallestRun = run;
                }
            }
            else if (run < 0L)
            {
                long rise = orderY[place] - orderY[place + 1];
                if (largestRun == 0L || Compare(rise, -run, largestRise, largestRun, 0) > 0)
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

    // Insertion sort of the almost sorted order at the trial: each exchange is one pair slope passed.
    private static void Sort(long* orderX, long* orderY, int* rows, int width,
        long numerator, long denominator, int power, int strict, long* passed)
    {
        for (int index = 1; index < width; index++)
        {
            long x = orderX[index];
            long y = orderY[index];
            int row = rows[index];
            int place = index - 1;
            while (place >= 0 && Before(x, y, row, orderX[place], orderY[place], rows[place], numerator, denominator, power, strict))
            {
                if (x > orderX[place])
                    *passed += 1L;
                else if (x < orderX[place])
                    *passed -= 1L;
                orderX[place + 1] = orderX[place];
                orderY[place + 1] = orderY[place];
                rows[place + 1] = rows[place];
                place--;
            }
            orderX[place + 1] = x;
            orderY[place + 1] = y;
            rows[place + 1] = row;
        }
    }
}
