namespace Supprocom.MathBlocks;

// The distance correlation of trailing windows, the one route of CoreCLR and the device (window.statistics.distance-correlation
// and its masked forms). Each series is rounded to whole multiples of 2^E, with E from the window's own range (max - min),
// in steps of 4, so that the range takes at most bits bits; distances are differences, so the level of the values does not
// matter. With a[i] the sum of member i's distances in x and b[i] in y, P the sum over pairs of dx dy and Tx, Ty the sums
// over pairs of the squared distances, the doubly centred moment times width^4 is
// width^2 * 2 P - 2 width * sum a[i] b[i] + (sum a)(sum b), and the variances are the same with a series against itself.
// One row entering and one leaving updates all of it in one pass over the window. Every number kept is a whole number and
// the three sums of products are added as 128-bit numbers, so a row's bits depend on its window only. A member's q is
// computed again from the series when it is needed; only the row sums are kept, and each fits 32 bits. Every step here is
// on whole numbers, so the device names no double precision: the values are quantised from their bits, and the last
// operations of a row (Correlation) are those of a double done by MathBlockSoftDouble. CoreCLR takes the same operations
// from its hardware (MathBlockWindowDistanceCorrelationKernel), with the same bits.
internal static unsafe class MathBlockDistanceWindow
{
    // UGG override: UGG7001
    // Why: fixed state layout of 14 longs for a sliding window: valid flag (1), two exponents (2), P, Tx, Ty, sum a, sum b (5),
    // and three 128-bit sums of products (a b, a a, b b) as low/high word pairs (6).
    public const int Totals = 14;

    // UGG override: UGG7001
    // Why: a 24-bit IEEE single significand shifted right by 25 or more bits is strictly below 0.5 and always rounds to 0.
    private const int ShiftedOutShift = -25;

    // The most bits of a range for which every whole number fits a signed 64-bit one: the largest b with
    // width (width - 1) 2^(2b) below 2^63, which bounds P, Tx, Ty and every a[i] b[i], and puts
    // every a[i] and b[i] below 2^32.
    public static int Bits(int width)
    {
        long pairs = (long)width * (width - 1);
        int length = 0;
        while (pairs > 0L)
        {
            length++;
            // UGG override: UGG7001
            // Why: halving by one bit per iteration counts the bit length of width * (width - 1).
            pairs >>= 1;
        }
        return (63 - length) / 2;
    }

    // The exponent of a double's bit pattern.
    private static int Exponent(ulong pattern)
    {
        // UGG override: UGG7001
        // Why: 2047 (0x7FF) masks the 11-bit biased exponent field of an IEEE 754 binary64 pattern.
        return (int)((pattern >> 52) & 2047UL) - 1023;
    }

    // The exponent of the unit: from the range, and no smaller than keeps the values themselves below 2^61 units. The range
    // is the difference rounded as a double rounds it.
    private static int Unit(float low, float high, int bits)
    {
        ulong range = MathBlockSoftDouble.Sub(Widen(high), Widen(low));
        int exponent = Exponent(range) + 1 - bits;
        float largest = high > -low ? high : -low;
        int lowest = Exponent(Widen(largest)) - 60;
        exponent = exponent > lowest ? exponent : lowest;
        return ((exponent + 3) >> 2) << 2;
    }

    private static ulong Widen(float value)
    {
        return MathBlockSoftDouble.FromSingle((uint)System.BitConverter.SingleToInt32Bits(value));
    }

    // Adds a product that is not negative to a 128-bit sum.
    private static void Add(ulong* low, ulong* high, long product)
    {
        ulong sum = *low + (ulong)product;
        *high += sum < *low ? 1UL : 0UL;
        *low = sum;
    }

    // The quantised value: the nearest whole number of units of 2^exponent, a half going to the even one. The value is its
    // mantissa times a power of two, so the mantissa is shifted by the difference of the exponents and rounded on the bits
    // shifted out. The unit keeps a finite value below 2^61 units; a value that is not finite gets some whole number, the
    // same one each time, and its rows are not computed or their output is invalid.
    private static long Quantise(float value, int exponent)
    {
        int pattern = System.BitConverter.SingleToInt32Bits(value);
        int field = (pattern >> 23) & 255;
        // UGG override: UGG7001
        // Why: 0x7FFFFF masks the 23-bit fraction field of an IEEE 754 binary32 pattern.
        uint mantissa = (uint)(pattern & 0x7FFFFF);
        if (field == 0)
            field = 1;
        else
            mantissa |= 0x800000U;
        int shift = field - 150 - exponent;
        long units = 0L;
        if (shift >= 0)
        {
            units = (long)mantissa << (shift & 63);
        }
        else if (shift > ShiftedOutShift)
        {
            uint whole = mantissa >> -shift;
            uint rest = mantissa & ((1U << -shift) - 1U);
            uint half = 1U << (-shift - 1);
            if (rest > half || (rest == half && (whole & 1U) != 0U))
                whole++;
            units = whole;
        }
        return pattern < 0 ? -units : units;
    }

    private static long Distance(long left, long right)
    {
        return left > right ? left - right : right - left;
    }

    // The window x[end - width + 1 .. end] and y, with bits from Bits(width). sums holds 2 * width row sums, a then b, each
    // a ring whose slot is the row modulo width. totals[0] is 0, or totals and sums hold the window that ended one row
    // earlier. Returns whether the window has distances (a constant series has none); Correlation then gives the row from the
    // totals, and the row is computed when that value is finite. The device takes the same parts in equal steps
    // (WindowModule): Units, then Slide or Begin and Pairs, then Moments.
    public static bool Row(float* x, float* y, int end, int width, int bits, long* totals, uint* sums)
    {
        int exponentX = 0;
        int exponentY = 0;
        if (!Units(x, y, end, width, bits, totals, &exponentX, &exponentY))
            return false;
        if (Slides(totals, exponentX, exponentY))
            Slide(x, y, end, width, exponentX, exponentY, totals, sums);
        else
        {
            Begin(totals, sums, width, exponentX, exponentY);
            Pairs(x, y, end, width, totals, sums, end - width + 2, long.MaxValue);
        }
        Moments(width, totals, sums);
        return true;
    }

    // The exponents of the window's two units; false for a constant series, which also drops the held window.
    public static bool Units(float* x, float* y, int end, int width, int bits, long* totals, int* exponentX, int* exponentY)
    {
        int first = end - width + 1;
        float lowX = x[first];
        float highX = lowX;
        float lowY = y[first];
        float highY = lowY;
        for (int row = first + 1; row <= end; row++)
        {
            float valueX = x[row];
            float valueY = y[row];
            lowX = valueX < lowX ? valueX : lowX;
            highX = valueX > highX ? valueX : highX;
            lowY = valueY < lowY ? valueY : lowY;
            highY = valueY > highY ? valueY : highY;
        }
        if (!(highX > lowX) || !(highY > lowY))
        {
            totals[0] = 0L;
            return false;
        }
        *exponentX = Unit(lowX, highX, bits);
        *exponentY = Unit(lowY, highY, bits);
        return true;
    }

    // Whether the held window, one row earlier, is in the same units.
    public static bool Slides(long* totals, int exponentX, int exponentY)
    {
        // UGG override: UGG7001
        // Why: totals[0] is the held-window valid flag (1L when totals and row sums hold the previous window, 0L otherwise).
        return totals[0] == 1L && totals[1] == exponentX && totals[2] == exponentY;
    }

    // The sums of products of the row sums, added as 128-bit numbers.
    public static void Moments(int width, long* totals, uint* sums)
    {
        uint* a = sums;
        uint* b = sums + width;
        ulong productsLow = 0UL;
        ulong productsHigh = 0UL;
        ulong squaresALow = 0UL;
        ulong squaresAHigh = 0UL;
        ulong squaresBLow = 0UL;
        ulong squaresBHigh = 0UL;
        for (int place = 0; place < width; place++)
        {
            Add(&productsLow, &productsHigh, (long)a[place] * b[place]);
            Add(&squaresALow, &squaresAHigh, (long)a[place] * a[place]);
            Add(&squaresBLow, &squaresBHigh, (long)b[place] * b[place]);
        }
        totals[8] = (long)productsLow;
        totals[9] = (long)productsHigh;
        totals[10] = (long)squaresALow;
        totals[11] = (long)squaresAHigh;
        totals[12] = (long)squaresBLow;
        totals[13] = (long)squaresBHigh;
    }

    // The value of the row whose window Row has just taken: the root of the covariance over the root of the product of the
    // variances, each moment width^2 * 2 P - 2 width * sum of products + product of the sums, every operation rounded as a
    // double.
    public static float Correlation(long* totals, int width)
    {
        ulong square = MathBlockSoftDouble.FromInt64((long)width * width);
        ulong twice = MathBlockSoftDouble.FromInt64(2L * width);
        ulong sa = MathBlockSoftDouble.FromInt64(totals[6]);
        ulong sb = MathBlockSoftDouble.FromInt64(totals[7]);
        ulong covariance = Moment(square, twice, totals[3], totals[8], totals[9], sa, sb);
        ulong varianceX = Moment(square, twice, totals[4], totals[10], totals[11], sa, sa);
        ulong varianceY = Moment(square, twice, totals[5], totals[12], totals[13], sb, sb);
        covariance = MathBlockSoftDouble.Less(0UL, covariance) ? covariance : 0UL;
        ulong ratio = MathBlockSoftDouble.Sqrt(
            MathBlockSoftDouble.Div(covariance, MathBlockSoftDouble.Sqrt(MathBlockSoftDouble.Mul(varianceX, varianceY))));
        return System.BitConverter.Int32BitsToSingle((int)MathBlockSoftDouble.ToSingle(ratio));
    }

    // square * (2 pairs) - twice * (the 128-bit sum) + first * second.
    private static ulong Moment(ulong square, ulong twice, long pairs, long low, long high, ulong first, ulong second)
    {
        ulong doubled = MathBlockSoftDouble.Mul(MathBlockSoftDouble.FromInt64(2L), MathBlockSoftDouble.FromInt64(pairs));
        ulong difference = MathBlockSoftDouble.Sub(
            MathBlockSoftDouble.Mul(square, doubled), MathBlockSoftDouble.Mul(twice, Wide((ulong)low, high)));
        return MathBlockSoftDouble.Add(difference, MathBlockSoftDouble.Mul(first, second));
    }

    // high * 2^64 + low as a double: the unsigned low word rounded once from its two exact halves, then the sum rounded.
    private static ulong Wide(ulong low, long high)
    {
        // UGG override: UGG7001
        // Why: 0xFFFFFFFFUL masks the low 32-bit half of low so FromInt64 receives a non-negative 32-bit value without sign extension.
        ulong rounded = MathBlockSoftDouble.Add(
            MathBlockSoftDouble.Mul(MathBlockSoftDouble.FromInt64((long)(low >> 32)), MathBlockSoftDouble.FromInt64(1L << 32)),
            MathBlockSoftDouble.FromInt64((long)(low & 0xFFFFFFFFUL)));
        ulong shift = MathBlockSoftDouble.Mul(MathBlockSoftDouble.FromInt64(1L << 32), MathBlockSoftDouble.FromInt64(1L << 32));
        return MathBlockSoftDouble.Add(MathBlockSoftDouble.Mul(MathBlockSoftDouble.FromInt64(high), shift), rounded);
    }

    // Empties the row sums and totals for a window that is built from its pairs.
    public static void Begin(long* totals, uint* sums, int width, int exponentX, int exponentY)
    {
        // UGG override: UGG7001
        // Why: sums stores the row-sum ring buffer for both series: width entries for a followed by width entries for b.
        for (int place = 0; place < 2 * width; place++)
            sums[place] = 0U;
        totals[0] = 0L;
        totals[1] = exponentX;
        totals[2] = exponentY;
        totals[3] = 0L;
        totals[4] = 0L;
        totals[5] = 0L;
    }

    // Adds the pairs of the window's rows from row on, each with the rows before it in the window, until at least limit pairs
    // are added or the window's last row is done. Returns the next row; past end the totals hold the window.
    public static int Pairs(
        float* x, float* y, int end, int width, long* totals, uint* sums, int row, long limit)
    {
        uint* a = sums;
        uint* b = sums + width;
        int first = end - width + 1;
        int exponentX = (int)totals[1];
        int exponentY = (int)totals[2];
        long p = totals[3];
        long tx = totals[4];
        long ty = totals[5];
        for (long added = 0L; row <= end && added < limit; row++)
        {
            long rowX = Quantise(x[row], exponentX);
            long rowY = Quantise(y[row], exponentY);
            int place = row % width;
            for (int other = first; other < row; other++)
            {
                long dx = Distance(rowX, Quantise(x[other], exponentX));
                long dy = Distance(rowY, Quantise(y[other], exponentY));
                int slot = other % width;
                a[place] += (uint)dx;
                a[slot] += (uint)dx;
                b[place] += (uint)dy;
                b[slot] += (uint)dy;
                p += dx * dy;
                tx += dx * dx;
                ty += dy * dy;
            }
            added += row - first;
        }
        totals[3] = p;
        totals[4] = tx;
        totals[5] = ty;
        if (row > end)
        {
            long sumA = 0L;
            long sumB = 0L;
            for (int place = 0; place < width; place++)
            {
                sumA += a[place];
                sumB += b[place];
            }
            totals[0] = 1L;
            totals[6] = sumA;
            totals[7] = sumB;
        }
        return row;
    }

    // The value at end takes the slot of the value that leaves, and the other members' row sums follow.
    public static void Slide(float* x, float* y, int end, int width, int exponentX, int exponentY, long* totals, uint* sums)
    {
        uint* a = sums;
        uint* b = sums + width;
        int first = end - width + 1;
        int newest = end % width;
        long oldX = Quantise(x[first - 1], exponentX);
        long oldY = Quantise(y[first - 1], exponentY);
        long newX = Quantise(x[end], exponentX);
        long newY = Quantise(y[end], exponentY);
        long sumX = 0L;
        long sumY = 0L;
        long goneX = 0L;
        long goneY = 0L;
        long p = 0L;
        long tx = 0L;
        long ty = 0L;
        int place = first % width;
        for (int row = first; row < end; row++)
        {
            long q = Quantise(x[row], exponentX);
            long r = Quantise(y[row], exponentY);
            long dxOld = Distance(q, oldX);
            long dyOld = Distance(r, oldY);
            long dx = Distance(q, newX);
            long dy = Distance(r, newY);
            a[place] = (uint)(a[place] + dx - dxOld);
            b[place] = (uint)(b[place] + dy - dyOld);
            sumX += dx;
            sumY += dy;
            goneX += dxOld;
            goneY += dyOld;
            p += dx * dy - dxOld * dyOld;
            tx += dx * dx - dxOld * dxOld;
            ty += dy * dy - dyOld * dyOld;
            place = place + 1 == width ? 0 : place + 1;
        }
        a[newest] = (uint)sumX;
        b[newest] = (uint)sumY;
        totals[3] += p;
        totals[4] += tx;
        totals[5] += ty;
        totals[6] += 2L * (sumX - goneX);
        totals[7] += 2L * (sumY - goneY);
    }
}
