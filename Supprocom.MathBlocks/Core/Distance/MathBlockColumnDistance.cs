namespace Supprocom.MathBlocks;

// The distance correlation of two whole columns, shared by CoreCLR and the device (statistics.distance-correlation), in
// count x log(count) steps. Each column is rounded to whole multiples of a power of two taken from its own range, with
// Bits(count) bits for the range. From sorted rows come the row sums a[i] and b[i] of the distances and the sum P over the
// pairs of rows of dx dy, as whole numbers, then the three doubly centred moments times count^4,
// 2 count (count * P - sum a[i] b[i]) + (sum a)(sum b) for the covariance and the same with a column against itself for the
// variances. The moments are exact; the first rounding is to a double, after every difference.
//
// Widths. count has L bits, so count < 2^L, and B = Bits(count) is the smaller of 31 and (127 - 3 L) / 2, rounded down. Then
// u, v <= 2^B (B is 31 up to 1,048,575 rows and 26 at 33,554,208 rows, where L is 25).
// One word (below 2^63): the sums of u and of v, a[i] and b[i] (below 2^(L + B), at most 2^51), and in a merge the counts and
// sums of one run with the values formed from them (below 2^(L + B + 1), at most 2^52).
// Two words: the sums of u * u and v * v (below 2^(L + 2 B), at most 2^82), sum a and sum b (below 2^(2 L + B), 2^76 at
// 33,554,208 rows), P and the sums of squared differences over the pairs (below 2^(2 L + 2 B - 1), 2^101), the sums of a b,
// a a and b b (below 2^(3 L + 2 B), at most 2^127), and signed count * P less such a sum (both parts below 2^127).
// Three words: a moment, below 2^(4 L + 2 B): count^4 times the square of a distance, 2^152 at 33,554,208 rows.
internal static unsafe class MathBlockColumnDistance
{
    // UGG override: UGG7001
    // Why: a 24-bit IEEE single significand shifted right by 25 or more bits is strictly below 0.5 and always rounds to 0.
    private const int ShiftedOutShift = -25;

    // The bits of a column's range: at most 31, so that a quantised value fits 32 bits, and small enough that the sum of count
    // products of two row sums stays below 2^127.
    public static int Bits(int count)
    {
        int length = 0;
        // UGG override: UGG7001
        // Why: halving by one bit per iteration counts the bit length of count.
        for (int rest = count; rest > 0; rest >>= 1)
            length++;
        // UGG override: UGG7001
        // Why: count^3 2^(2 bits) stays below 2^127.
        int bits = (127 - (3 * length)) / 2;
        // UGG override: UGG7001
        // Why: a range of 2^31 units is the largest that a 32-bit quantised value holds.
        return bits < 31 ? bits : 31;
    }

    // The distance correlation, NaN for a constant column. The caller makes it NaN for a value that is not finite. state holds
    // 8 * count 4-byte values and starts on a multiple of 8 bytes: the row sums a and b (8 bytes a row), then the quantised
    // values u and v, each less its column's smallest, the order of the rows and the other array of its merges.
    public static float Correlation(float* x, float* y, int count, uint* state)
    {
        // UGG override: UGG7001
        // Why: the lowest and the highest value of both series.
        float* extremes = stackalloc float[4];
        Extremes(x, y, count, extremes);
        if (!(extremes[1] > extremes[0]) || !(extremes[3] > extremes[2]))
            return System.BitConverter.Int32BitsToSingle(0x7FC00000);
        int bits = Bits(count);
        int exponentX = Unit(extremes[0], extremes[1], bits);
        int exponentY = Unit(extremes[2], extremes[3], bits);
        ulong* a = (ulong*)state;
        ulong* b = a + count;
        uint* u = state + (4L * count);
        uint* v = state + (5L * count);
        int* order = (int*)(state + (6L * count));
        int* spare = (int*)(state + (7L * count));
        ulong totalU = 0UL;
        ulong totalV = 0UL;
        ulong* squaresU = stackalloc ulong[2];
        ulong* squaresV = stackalloc ulong[2];
        ulong* pairs = stackalloc ulong[2];
        ulong* totalA = stackalloc ulong[2];
        ulong* totalB = stackalloc ulong[2];
        ulong* productsAB = stackalloc ulong[2];
        ulong* productsAA = stackalloc ulong[2];
        ulong* productsBB = stackalloc ulong[2];
        for (int word = 0; word < 2; word++)
        {
            squaresU[word] = 0UL;
            squaresV[word] = 0UL;
            totalA[word] = 0UL;
            totalB[word] = 0UL;
            productsAB[word] = 0UL;
            productsAA[word] = 0UL;
            productsBB[word] = 0UL;
        }

        long lowX = Quantise(extremes[0], exponentX);
        long lowY = Quantise(extremes[2], exponentY);
        for (int row = 0; row < count; row++)
        {
            u[row] = (uint)(Quantise(x[row], exponentX) - lowX);
            v[row] = (uint)(Quantise(y[row], exponentY) - lowY);
            order[row] = row;
            totalU += u[row];
            totalV += v[row];
            Add(squaresU, (ulong)u[row] * u[row], 0UL);
            Add(squaresV, (ulong)v[row] * v[row], 0UL);
        }

        // The first merge sort puts the rows in the order of x; its sum is of no use. The second starts from that order.
        MergeRows(u, v, order, spare, count, pairs);
        RowSums(u, order, count, totalU, a);
        MergeRows(v, u, order, spare, count, pairs);
        RowSums(v, order, count, totalV, b);
        for (int row = 0; row < count; row++)
        {
            Add(totalA, a[row], 0UL);
            Add(totalB, b[row], 0UL);
            AddProduct(productsAB, a[row], b[row]);
            AddProduct(productsAA, a[row], a[row]);
            AddProduct(productsBB, b[row], b[row]);
        }

        // The variances take the sum over the pairs of the squared differences, count * sum u^2 - (sum u)^2.
        ulong* spreadU = stackalloc ulong[2];
        ulong* spreadV = stackalloc ulong[2];
        Spread((ulong)count, squaresU, totalU, spreadU);
        Spread((ulong)count, squaresV, totalV, spreadV);
        ulong covariance = Moment((ulong)count, pairs, productsAB, totalA, totalB);
        ulong varianceX = Moment((ulong)count, spreadU, productsAA, totalA, totalA);
        ulong varianceY = Moment((ulong)count, spreadV, productsBB, totalB, totalB);
        ulong ratio = MathBlockSoftDouble.Sqrt(
            MathBlockSoftDouble.Div(covariance, MathBlockSoftDouble.Sqrt(MathBlockSoftDouble.Mul(varianceX, varianceY))));
        return System.BitConverter.Int32BitsToSingle((int)MathBlockSoftDouble.ToSingle(ratio));
    }

    // The smallest and largest value of each series, as low x, high x, low y, high y. A first value that is NaN stays and a
    // later one is left out.
    private static void Extremes(float* x, float* y, int count, float* extremes)
    {
        float lowX = x[0];
        float highX = lowX;
        float lowY = y[0];
        float highY = lowY;
        for (int row = 1; row < count; row++)
        {
            float valueX = x[row];
            float valueY = y[row];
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

    // The exponent of a double's bit pattern.
    public static int Exponent(ulong pattern)
    {
        // UGG override: UGG7001
        // Why: 2047 (0x7FF) masks the 11-bit biased exponent field of an IEEE 754 binary64 pattern.
        return (int)((pattern >> 52) & 2047UL) - 1023;
    }

    public static ulong Widen(float value)
    {
        return MathBlockSoftDouble.FromSingle((uint)System.BitConverter.SingleToInt32Bits(value));
    }

    // The quantised value: the nearest whole number of units of 2^exponent, a half going to the even one. The value is its
    // mantissa times a power of two, so the mantissa is shifted by the difference of the exponents and rounded on the bits
    // shifted out. The unit keeps a finite value below 2^61 units; a value that is not finite gets some whole number, the
    // same one each time, and the output is then invalid.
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

    // The exponent of the unit: the range, rounded as a double rounds it, takes at most bits bits. Two different singles
    // differ by at least 2^-24 of the larger magnitude, so a quantised value stays below 2^57 units.
    private static int Unit(float low, float high, int bits)
    {
        ulong range = MathBlockSoftDouble.Sub(Widen(high), Widen(low));
        return Exponent(range) + 1 - bits;
    }

    // Adds a two-word number to a two-word sum, modulo 2^128, so that a signed one is added as it is.
    private static void Add(ulong* sum, ulong low, ulong high)
    {
        ulong joined = sum[0] + low;
        sum[1] += high + (joined < low ? 1UL : 0UL);
        sum[0] = joined;
    }

    // Adds the product of two numbers without a sign.
    private static void AddProduct(ulong* sum, ulong first, ulong second)
    {
        ulong low = 0UL;
        ulong high = MathBlockSoftDouble.MulHiWords(first, second, out low);
        Add(sum, low, high);
    }

    // Adds first * second, first not negative and second signed.
    private static void AddSigned(ulong* sum, long first, long second)
    {
        ulong low = 0UL;
        ulong high = MathBlockSoftDouble.MulHiWords((ulong)first, (ulong)second, out low);
        high -= second < 0L ? (ulong)first : 0UL;
        Add(sum, low, high);
    }

    // Sorts the rows in order by their key with a stable merge sort and gives in sum, over the pairs of rows, (carried of the
    // later - carried of the earlier) * |difference of the keys|, earlier and later by the order at the start. That is the sum
    // of |difference of carried| * |difference of the keys| when the order starts ascending in carried.
    private static void MergeRows(uint* key, uint* carried, int* order, int* spare, int count, ulong* sum)
    {
        sum[0] = 0UL;
        sum[1] = 0UL;
        // The sum of carried * key over the rows taken from the left run less that over the rest of it.
        ulong* both = stackalloc ulong[2];
        int* from = order;
        int* to = spare;
        for (long width = 1L; width < count; width += width)
        {
            for (long start = 0L; start < count; start += width + width)
            {
                int middle = (int)(start + width < count ? start + width : count);
                int end = (int)(start + width + width < count ? start + width + width : count);
                // The same differences, taken less rest, of the count and of the sums of carried and of key.
                long rows = start - middle;
                long carriedRows = 0L;
                long keys = 0L;
                both[0] = 0UL;
                both[1] = 0UL;
                for (int index = (int)start; index < middle; index++)
                {
                    int row = from[index];
                    carriedRows -= carried[row];
                    keys -= key[row];
                    AddSigned(both, carried[row], -(long)key[row]);
                }

                int left = (int)start;
                int right = middle;
                for (int place = (int)start; place < end; place++)
                {
                    if (right >= end || (left < middle && key[from[left]] <= key[from[right]]))
                    {
                        int row = from[left++];
                        // UGG override: UGG7001
                        // Why: a row that moves from the rest to the taken ones changes their difference by twice its part.
                        rows += 2L;
                        // UGG override: UGG7001
                        // Why: as above.
                        carriedRows += 2L * carried[row];
                        // UGG override: UGG7001
                        // Why: as above.
                        keys += 2L * key[row];
                        // UGG override: UGG7001
                        // Why: as above.
                        AddSigned(both, 2L * carried[row], key[row]);
                        to[place] = row;
                    }
                    else
                    {
                        int row = from[right++];
                        // The taken rows of the left run have a key at most this row's, the rest a larger one.
                        AddSigned(sum, carried[row], (rows * key[row]) - keys);
                        AddSigned(sum, key[row], -carriedRows);
                        Add(sum, both[0], both[1]);
                        to[place] = row;
                    }
                }
            }

            int* other = from;
            from = to;
            to = other;
        }

        if (from != order)
            for (int index = 0; index < count; index++)
                order[index] = from[index];
    }

    // The sum of each row's distances to all rows, from the rows in ascending order of their values.
    private static void RowSums(uint* values, int* order, int count, ulong total, ulong* sums)
    {
        long all = (long)total;
        long before = 0L;
        for (int place = 0; place < count; place++)
        {
            int row = order[place];
            long value = values[row];
            sums[row] = (ulong)((value * place) - before + (all - before) - (value * (count - place)));
            before += value;
        }
    }

    // count * squares - total^2, which is not negative and fits two words.
    private static void Spread(ulong count, ulong* squares, ulong total, ulong* spread)
    {
        ulong low = 0UL;
        ulong high = MathBlockSoftDouble.MulHiWords(squares[0], count, out low) + (squares[1] * count);
        ulong squareLow = 0UL;
        ulong squareHigh = MathBlockSoftDouble.MulHiWords(total, total, out squareLow);
        spread[0] = low - squareLow;
        spread[1] = high - squareHigh - (low < squareLow ? 1UL : 0UL);
    }

    // 2 count (count * pairs - products) + first * second as a double. The difference in brackets is signed and fits two words;
    // times 2 count, and the product of the two totals, need a third word.
    private static ulong Moment(ulong count, ulong* pairs, ulong* products, ulong* first, ulong* second)
    {
        ulong scaledLow = 0UL;
        ulong scaledHigh = MathBlockSoftDouble.MulHiWords(pairs[0], count, out scaledLow) + (pairs[1] * count);
        ulong differenceLow = scaledLow - products[0];
        ulong differenceHigh = scaledHigh - products[1] - (scaledLow < products[0] ? 1UL : 0UL);
        ulong* moment = stackalloc ulong[3];
        // UGG override: UGG7001
        // Why: the factor 2 count of the centred moment.
        ulong twice = 2UL * count;
        moment[2] = 0UL;
        ulong low = 0UL;
        moment[1] = MathBlockSoftDouble.MulHiWords(differenceLow, twice, out low);
        moment[0] = low;
        ulong high = MathBlockSoftDouble.MulHiWords(differenceHigh, twice, out low);
        // A negative difference has the top bit of its high word set.
        high -= (long)differenceHigh < 0L ? twice : 0UL;
        AddAt(moment, 1, low);
        moment[2] += high;
        // The product of the two totals by words; the part of first[1] * second[1] above the third word is zero.
        ulong part = MathBlockSoftDouble.MulHiWords(first[0], second[0], out low);
        AddAt(moment, 0, low);
        AddAt(moment, 1, part);
        part = MathBlockSoftDouble.MulHiWords(first[0], second[1], out low);
        AddAt(moment, 1, low);
        moment[2] += part;
        part = MathBlockSoftDouble.MulHiWords(first[1], second[0], out low);
        AddAt(moment, 1, low);
        moment[2] += part;
        moment[2] += first[1] * second[1];
        ulong shift = MathBlockSoftDouble.Mul(MathBlockSoftDouble.FromInt64(1L << 32), MathBlockSoftDouble.FromInt64(1L << 32));
        ulong value = MathBlockSoftDouble.Add(MathBlockSoftDouble.Mul(Word(moment[2]), shift), Word(moment[1]));
        return MathBlockSoftDouble.Add(MathBlockSoftDouble.Mul(value, shift), Word(moment[0]));
    }

    // Adds a word to a three-word number at a word place, with the carry.
    private static void AddAt(ulong* words, int place, ulong word)
    {
        ulong carry = word;
        // UGG override: UGG7001
        // Why: three words.
        for (int index = place; index < 3; index++)
        {
            ulong joined = words[index] + carry;
            carry = joined < carry ? 1UL : 0UL;
            words[index] = joined;
        }
    }

    // A word without a sign as a double, from its two exact halves.
    private static ulong Word(ulong word)
    {
        // UGG override: UGG7001
        // Why: 0xFFFFFFFFUL masks the low 32-bit half.
        return MathBlockSoftDouble.Add(
            MathBlockSoftDouble.Mul(MathBlockSoftDouble.FromInt64((long)(word >> 32)), MathBlockSoftDouble.FromInt64(1L << 32)),
            MathBlockSoftDouble.FromInt64((long)(word & 0xFFFFFFFFUL)));
    }
}
