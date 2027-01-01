namespace Supprocom.MathBlocks;

// The distance correlation of trailing windows, shared by CoreCLR and the device (window.statistics.distance-correlation).
// Each series is rounded to whole multiples of 2^E, with E from the window's own range (max - min),
// in steps of 4, so that the range takes at most bits bits; distances are differences, so the level of the values does not
// matter. With a[i] the sum of member i's distances in x and b[i] in y, P the sum over pairs of dx dy and Tx, Ty the sums
// over pairs of the squared distances, the doubly centred moment times width^4 is
// width^2 * 2 P - 2 width * sum a[i] b[i] + (sum a)(sum b), and the variances are the same with a series against itself.
//
// The state of a window, with slot = row % width: q[slot] and r[slot], the low 32 bits of the quantised values (a
// difference inside a window fits 32 bits, so the low halves give it exactly), a[slot] and b[slot], the row sums (each
// fits 32 bits), and seven running numbers: P, sum a, sum b, and the sums of the quantised values and of their squares for
// x and for y, modulo 2^64. Those four wrap, so they are added and multiplied as ulong, the signed overflow of which is
// undefined in CUDA C++. Tx is width * (sum of squares) - sum^2, which is below 2^63 and therefore exact modulo 2^64.
// One row entering and one leaving updates all of it in one pass over the slots. The pass has nine accumulators: the sum
// of dx dy, the sums of the new member's distances in x and y, and the low and the high 32 bits of the three sums of
// products a b, a a and b b, so that these are added as 128-bit numbers. Every number kept is a whole number, so a row's
// bits depend on its window only, whatever the order of the slots. Every step here is on whole numbers, so the device
// names no double precision: the values are quantised from their bits, and the last operations of a row (Correlation) are
// those of a double done by MathBlockSoftDouble. CoreCLR takes the same operations from its hardware
// (MathBlockWindowDistanceCorrelationKernel), with the same bits.
internal static unsafe class MathBlockDistanceWindow
{
    // UGG override: UGG7001
    // Why: the 11 totals of a row: P, Tx, Ty, sum a, sum b, and three 128-bit sums of products (a b, a a, b b) as low and
    // high word pairs.
    public const int Totals = 11;

    // UGG override: UGG7001
    // Why: the seven running numbers of a window: P, sum a, sum b, and the sums of q and q * q and of r and r * r.
    public const int Running = 7;

    // UGG override: UGG7001
    // Why: the nine accumulators of one pass: the sum of dx dy, of dx and of dy, three low and three high sums of products.
    public const int Accumulators = 9;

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

    // The quantised value: the nearest whole number of units of 2^exponent, a half going to the even one. The value is its
    // mantissa times a power of two, so the mantissa is shifted by the difference of the exponents and rounded on the bits
    // shifted out. The unit keeps a finite value below 2^61 units; a value that is not finite gets some whole number, the
    // same one each time, and its rows are not computed or their output is invalid.
    public static long Quantise(float value, int exponent)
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

    // |left - right| of two values of one window, from their low halves.
    public static uint Difference(int left, int right)
    {
        uint difference = (uint)left - (uint)right;
        return (int)difference < 0 ? 0U - difference : difference;
    }

    // The smallest and largest value of each series over the rows first + from, first + from + step, ... below
    // first + width, as low x, high x, low y, high y. Every part starts from the window's first value, so that a first value
    // that is NaN stays and a later one is left out.
    public static void Extremes(float* x, float* y, int first, int from, int step, int width, float* extremes)
    {
        float lowX = x[first];
        float highX = lowX;
        float lowY = y[first];
        float highY = lowY;
        for (int offset = from; offset < width; offset += step)
        {
            float valueX = x[first + offset];
            float valueY = y[first + offset];
            lowX = valueX < lowX ? valueX : lowX;
            highX = valueX > highX ? valueX : highX;
            lowY = valueY < lowY ? valueY : lowY;
            highY = valueY > highY ? valueY : highY;
        }
        extremes[0] = lowX;
        extremes[1] = highX;
        extremes[2] = lowY;
        extremes[3] = highY;
    }

    // The exponents of the window's two units; false for a constant series.
    public static bool Units(float* extremes, int bits, int* exponentX, int* exponentY)
    {
        if (!(extremes[1] > extremes[0]) || !(extremes[3] > extremes[2]))
            return false;
        *exponentX = Unit(extremes[0], extremes[1], bits);
        *exponentY = Unit(extremes[2], extremes[3], bits);
        return true;
    }

    // The most threads that share one window.
    // UGG override: UGG7001
    // Why: the threads of a warp.
    public const int WarpLanes = 32;

    // The 4-byte values of scratch a whole column of count values needs: one window of that width, shared by a warp. A
    // block whose threads do not share it needs less.
    public static long ColumnScratchValues(long count)
    {
        return WarpLanes * ScratchValues(count, WarpLanes);
    }

    // The threads that share one window: the 32 of a warp when the block size is a multiple of 32, and one otherwise.
    public static int Lanes(int blockSize)
    {
        return blockSize % 32 == 0 ? 32 : 1;
    }

    // The most slots of a window of width members that one of those threads does. The window Spearman correlation shares
    // its window in the same way and keeps two 4-byte values per slot.
    public static long Slots(long width, int blockSize)
    {
        int lanes = Lanes(blockSize);
        return (width + lanes - 1L) / lanes;
    }

    // The 4-byte values of scratch one thread of a block needs: q, r, a and b of its slots, the
    // 11 totals (22 values) of one row of a batch, and the units (3 values), rounded to an even number.
    public static long ScratchValues(long width, int blockSize)
    {
        // 4 values per slot of the thread, 22 for the totals, 3 for the units and 1 that keeps 64-bit values aligned.
        return (4L * Slots(width, blockSize)) + 26L;
    }

    // Before the pass of a slide: the entering value takes the slot of the leaving one, whose row sums start again.
    public static void Enter(int* q, int* r, uint* a, uint* b, int slot, int newX, int newY, int oldX, int oldY)
    {
        q[slot] = newX;
        r[slot] = newY;
        a[slot] = Difference(newX, oldX);
        b[slot] = Difference(newY, oldY);
    }

    // One slot of the pass of a slide. The entering value's own slot ends with row sums of 0.
    public static void Slot(int* q, int* r, uint* a, uint* b, int slot, int newX, int newY, int oldX, int oldY, long* pass)
    {
        uint dx = Difference(q[slot], newX);
        uint dy = Difference(r[slot], newY);
        uint goneX = Difference(q[slot], oldX);
        uint goneY = Difference(r[slot], oldY);
        uint sumA = a[slot] + dx - goneX;
        uint sumB = b[slot] + dy - goneY;
        a[slot] = sumA;
        b[slot] = sumB;
        pass[0] += (long)((ulong)dx * dy) - (long)((ulong)goneX * goneY);
        pass[1] += dx;
        pass[2] += dy;
        Products(pass, sumA, sumB);
    }

    // Adds the halves of a b, a a and b b of one member.
    private static void Products(long* pass, uint a, uint b)
    {
        Split(pass, 3, (ulong)a * b);
        Split(pass, 4, (ulong)a * a);
        Split(pass, 5, (ulong)b * b);
    }

    private static void Split(long* pass, int place, ulong product)
    {
        // UGG override: UGG7001
        // Why: 0xFFFFFFFFUL masks the low half of a product; the high half is accumulated three places further on.
        pass[place] += (long)(product & 0xFFFFFFFFUL);
        pass[place + 3] += (long)(product >> 32);
    }

    // After the pass of a slide: the entering member's row sums take its slot, and the running numbers follow. newX, newY,
    // oldX and oldY are the quantised values of the entering and the leaving row, goneA and goneB the leaving row's sums.
    public static void Slid(
        uint* a, uint* b, int slot, long newX, long newY, long oldX, long oldY, uint goneA, uint goneB, long* pass, long* running)
    {
        // The pass took this product away at the entering slot, which held the leaving value's distances.
        pass[0] += (long)((ulong)Difference((int)newX, (int)oldX) * Difference((int)newY, (int)oldY));
        uint sumA = (uint)pass[1];
        uint sumB = (uint)pass[2];
        a[slot] = sumA;
        b[slot] = sumB;
        Products(pass, sumA, sumB);
        running[0] += pass[0];
        running[1] += 2L * ((long)sumA - goneA);
        running[2] += 2L * ((long)sumB - goneB);
        // The sums wrap, so they are formed without a sign.
        running[3] = (long)((ulong)running[3] + (ulong)newX - (ulong)oldX);
        running[4] = (long)((ulong)running[4] + ((ulong)newX * (ulong)newX) - ((ulong)oldX * (ulong)oldX));
        running[5] = (long)((ulong)running[5] + (ulong)newY - (ulong)oldY);
        running[6] = (long)((ulong)running[6] + ((ulong)newY * (ulong)newY) - ((ulong)oldY * (ulong)oldY));
    }

    // Building a window: the quantised values of one row take its slot and join the sums of the values and of their squares.
    public static void Place(float* x, float* y, int row, int slot, int exponentX, int exponentY, int* q, int* r, long* running)
    {
        long valueX = Quantise(x[row], exponentX);
        long valueY = Quantise(y[row], exponentY);
        q[slot] = (int)valueX;
        r[slot] = (int)valueY;
        running[3] = (long)((ulong)running[3] + (ulong)valueX);
        running[4] = (long)((ulong)running[4] + ((ulong)valueX * (ulong)valueX));
        running[5] = (long)((ulong)running[5] + (ulong)valueY);
        running[6] = (long)((ulong)running[6] + ((ulong)valueY * (ulong)valueY));
    }

    // Adds the distances of the member in slot to the slots from .. to - 1 to its row sums, and returns the sum of dx dy.
    public static long Distances(int* q, int* r, int slot, int from, int to, uint* sumA, uint* sumB)
    {
        int valueX = q[slot];
        int valueY = r[slot];
        long products = 0L;
        for (int other = from; other < to; other++)
        {
            uint dx = Difference(q[other], valueX);
            uint dy = Difference(r[other], valueY);
            *sumA += dx;
            *sumB += dy;
            products += (long)((ulong)dx * dy);
        }
        return products;
    }

    // Building a window: one member's row sums join the pass, whose first accumulator ends as 2 P.
    public static void Built(uint* a, uint* b, int slot, uint sumA, uint sumB, long products, long* pass)
    {
        a[slot] = sumA;
        b[slot] = sumB;
        pass[0] += products;
        pass[1] += sumA;
        pass[2] += sumB;
        Products(pass, sumA, sumB);
    }

    // The running numbers P, sum a and sum b of a window that has been built.
    public static void Begun(long* pass, long* running)
    {
        running[0] = pass[0] / 2L;
        running[1] = pass[1];
        running[2] = pass[2];
    }

    // The totals of a row from the running numbers and the sums of products of its pass.
    public static void Moments(int width, long* running, long* pass, long* totals)
    {
        totals[0] = running[0];
        // Tx and Ty fit a signed number, so the differences of the wrapped sums are them.
        totals[1] = (long)(((ulong)width * (ulong)running[4]) - ((ulong)running[3] * (ulong)running[3]));
        totals[2] = (long)(((ulong)width * (ulong)running[6]) - ((ulong)running[5] * (ulong)running[5]));
        totals[3] = running[1];
        totals[4] = running[2];
        // UGG override: UGG7001
        // Why: three sums of products: a b, a a and b b.
        for (int sum = 0; sum < 3; sum++)
        {
            ulong low = (ulong)pass[3 + sum];
            ulong high = (ulong)pass[6 + sum];
            ulong joined = low + (high << 32);
            totals[5 + (2 * sum)] = (long)joined;
            totals[6 + (2 * sum)] = (long)((high >> 32) + (joined < low ? 1UL : 0UL));
        }
    }

    // The value of the row with these totals: the root of the covariance over the root of the product of the
    // variances, each moment width^2 * 2 P - 2 width * sum of products + product of the sums, every operation rounded as a
    // double.
    public static float Correlation(long* totals, int width)
    {
        ulong square = MathBlockSoftDouble.FromInt64((long)width * width);
        ulong twice = MathBlockSoftDouble.FromInt64(2L * width);
        ulong sa = MathBlockSoftDouble.FromInt64(totals[3]);
        ulong sb = MathBlockSoftDouble.FromInt64(totals[4]);
        ulong covariance = Moment(square, twice, totals[0], totals[5], totals[6], sa, sb);
        ulong varianceX = Moment(square, twice, totals[1], totals[7], totals[8], sa, sa);
        ulong varianceY = Moment(square, twice, totals[2], totals[9], totals[10], sb, sb);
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
}
