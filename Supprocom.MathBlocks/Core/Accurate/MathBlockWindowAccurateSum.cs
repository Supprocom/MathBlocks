namespace Supprocom.MathBlocks;

// The exact statistics of trailing windows, one source for CoreCLR and the device: the exact sum of a window and the exact
// sum of its squares, slid along the series. Both are whole numbers, so a value that leaves the window is subtracted
// exactly and nothing drifts. Plain static methods over pointers; Run holds its state itself.
//
// The state: 29 signed 64-bit chunks, chunk i of a sum counting units of 2^(32 i) of its unit. Chunks 0 to 9 are
// S1 = sum x in units of 2^-149, chunks 10 to 28 are S2 = sum x^2 in units of 2^-298. Three ints: the values of the window
// that are infinite or NaN, and a range low .. high such that every nonzero chunk of S1 lies in low .. high + 1 and every
// one of S2 in 2 low .. 2 high + 3. Adding or subtracting a value widens the range to it, a read narrows it to the chunks
// that are left, and reads go over those only; the result is the same for any range that holds them.
//
// Sizes: a finite single is below 2^277 units of 2^-149 and a window has fewer than 2^31 values, so S1 is below 2^308 and,
// with its sign, fits 10 parts of 32 bits; S2 is below 2^585 and fits 19. The variance's numerator N = w S2 - S1^2 is
// below 2^616 and takes 20 parts and one for the carry. A value puts less than 2^32 into a chunk, and a chunk holds the
// sum over at most w + 1 values, so it stays below 2^63 and no carry is needed between reads.
//
// Sum and mean are S1 and S1 / w, the variance N / w / w or N / w / (w - 1): the exact value, rounded once to the nearest
// single, ties to even. N is 0 exactly when all values of the window compare equal.
internal static unsafe class MathBlockWindowAccurateSum
{
    private enum Statistic
    {
        Sum = 0,
        Mean = 1,
        PopulationVariance = 2,
        SampleVariance = 3,
        PopulationStandardDeviation = 4,
        SampleStandardDeviation = 5
    }

    private static int FirstDivisor(int statistic, int width)
    {
        switch ((Statistic)statistic)
        {
            case Statistic.Sum:
                return 1;
            default:
                return width;
        }
    }

    private static int SecondDivisor(int statistic, int width)
    {
        switch ((Statistic)statistic)
        {
            case Statistic.Sum:
            case Statistic.Mean:
                return 1;
            case Statistic.SampleVariance:
            case Statistic.SampleStandardDeviation:
                return width - 1;
            default:
                return width;
        }
    }

    private static bool UsesSquares(int statistic)
    {
        switch ((Statistic)statistic)
        {
            case Statistic.PopulationVariance:
            case Statistic.SampleVariance:
            case Statistic.PopulationStandardDeviation:
            case Statistic.SampleStandardDeviation:
                return true;
            default:
                return false;
        }
    }

    private static bool IsStandardDeviation(int statistic)
    {
        switch ((Statistic)statistic)
        {
            case Statistic.PopulationStandardDeviation:
            case Statistic.SampleStandardDeviation:
                return true;
            default:
                return false;
        }
    }

    // The statistic of the windows of width values ending at rows begin to end - 1 of x, first to last. statistic: 0 sum,
    // 1 mean, 2 population variance, 3 sample variance, 4 population standard deviation, 5 sample standard deviation.
    // Reads x from max(0, begin - width + 1) to end - 1. Writes row r to rows[r - begin] and computed[r - begin], either of
    // which may be null: NaN and 0 where the row has no value, which is a warm-up row, a window with an infinity or NaN, a
    // sample statistic of one value or a result beyond the singles. A row's bits don't depend on begin or end.
    internal static void Run(float* x, int begin, int end, int width, int statistic, float* rows, byte* computed)
    {
        // The 29 chunks of the state (ten of S1 and nineteen of S2) and the three tally ints.
        long* state = stackalloc long[29];
        int* tally = stackalloc int[3];
        for (var index = 28; index >= 0; index--)
            state[index] = 0L;
        tally[0] = 0;
        // Above every chunk a value can touch first, so the first value sets the lowest chunk.
        tally[1] = 8;
        tally[2] = -1;

        // What a read works in: 10 parts for S1, 19 for S2, 21 for N and 4 for the quotient, and the 21 chunks of N. It is made
        // once for the run, because CoreCLR clears it.
        uint* parts = stackalloc uint[54];
        long* chunks = stackalloc long[21];

        // The two divisors of the statistic and their reciprocals, once for the run: the second is 0 for a sample statistic
        // of one value.
        var first = FirstDivisor(statistic, width);
        var second = SecondDivisor(statistic, width);
        // Two divisors of four words each.
        uint* divisors = stackalloc uint[8];
        Reciprocal((uint)first, divisors);
        Reciprocal(second > 0 ? (uint)second : 1U, divisors + 4);

        // The sum and the mean read S1 only.
        var squares = UsesSquares(statistic);
        var standardDeviation = IsStandardDeviation(statistic);
        for (var index = begin - width + 1 > 0 ? begin - width + 1 : 0; index < begin; index++)
            Add(state, tally, x[index], 1, squares);
        for (var row = begin; row < end; row++)
        {
            Add(state, tally, x[row], 1, squares);
            var value = System.BitConverter.Int32BitsToSingle(0x7fc00000);
            if (row >= width - 1)
            {
                if (second != 0)
                {
                    var half = 0;
                    value = Read(state, tally, width, statistic, divisors, parts, chunks, &half);
                    if (standardDeviation)
                        value = Scale(MathBlockWindowRoot.Of(value), half);
                }

                Add(state, tally, x[row - width + 1], -1, squares);
            }

            var finite = float.IsFinite(value);
            if (rows != null)
                rows[row - begin] = finite ? value : System.BitConverter.Int32BitsToSingle(0x7fc00000);
            if (computed != null)
                computed[row - begin] = (byte)(finite ? 1 : 0);
        }
    }

    // Adds (sign 1) or subtracts (sign -1) a value: its significand shifted by its exponent lies in two chunks of S1, and
    // with squares the exact 48-bit square of the significand, shifted by twice as much, in three chunks of S2.
    private static void Add(long* state, int* tally, float value, int sign, bool squares)
    {
        var bits = System.BitConverter.SingleToInt32Bits(value);
        var biased = (bits >> 23) & 255;
        // Biased exponent 255 (0xFF) is the IEEE 754 single encoding for infinity and NaN.
        if (biased == 255)
        {
            MathBlockTrace.RecordBranch(176);
            tally[0] += sign;
            return;
        }

        // Low 23-bit fraction plus the implicit leading bit for normal singles.
        var significand = ((uint)bits << 9) >> 9;
        if (biased != 0)
            significand |= 0x00800000U;
        if (significand == 0U)
            return;
        var shift = biased == 0 ? 0 : biased - 1;
        var chunk = shift >> 5;
        if (chunk < tally[1])
            tally[1] = chunk;
        if (chunk > tally[2])
            tally[2] = chunk;
        var wide = (ulong)significand << (shift & 31);
        long direction = bits < 0 ? -sign : sign;
        state[chunk] += direction * (long)(uint)wide;
        state[chunk + 1] += direction * (long)(wide >> 32);
        if (!squares)
            return;

        var square = (ulong)significand * significand;
        var position = shift + shift;
        var offset = position & 31;
        // The chunks of S2 follow the ten chunks of S1.
        var target = 10 + (position >> 5);
        var rest = square >> (32 - offset);
        state[target] += sign * (long)(uint)(square << offset);
        state[target + 1] += sign * (long)(uint)rest;
        state[target + 2] += sign * (long)(rest >> 32);
    }

    // The statistic of the values in the state. For a standard deviation the result is the variance as m, with *half such
    // that the variance is m 4^*half: the deviation is Scale(the square root of m, *half).
    private static float Read(long* state, int* tally, int width, int statistic, uint* divisors, uint* parts, long* chunks, int* half)
    {
        if (tally[0] != 0)
            return System.BitConverter.Int32BitsToSingle(0x7fc00000);
        var low = tally[1];
        var high = tally[2];
        if (low > high)
        {
            low = 0;
            high = 0;
        }

        // The chunks of S2 follow the ten chunks of S1. Chunks that a value has left are exactly 0: the range narrows again, so a large value costs only while it is in
        // the window.
        long* squareChunks = state + 10;
        // The top chunk of S1 in the range is high + 1, those of S2 are 2 high + 2 and 2 high + 3.
        while (high > low && state[high + 1] == 0L && squareChunks[2 * high + 2] == 0L && squareChunks[2 * high + 3] == 0L)
            high--;
        while (low < high && state[low] == 0L && squareChunks[2 * low] == 0L && squareChunks[2 * low + 1] == 0L)
            low++;
        if (tally[1] <= tally[2])
        {
            tally[1] = low;
            tally[2] = high;
        }

        uint* sum = parts;
        // The quotient follows the 50 parts of S1, S2 and N.
        uint* quotient = parts + 50;
        var negative = Load(state, low, high + 1, sum);
        if (!UsesSquares(statistic))
            return Round(sum, low, high + 2, -149, divisors, quotient, negative, false, half);

        // The parts of S2 follow the ten parts of S1.
        uint* squares = parts + 10;
        // S2 lies in chunks 2 low to 2 high + 3.
        Load(squareChunks, 2 * low, 2 * high + 3, squares);

        // The parts of N follow the 29 parts of S1 and S2.
        // N = w S2 - S1^2, never negative: the products of two parts, split into their halves.
        uint* numerator = parts + 29;
        var first = 2 * low;
        // The highest product of two parts of S1 ends in chunk 2 high + 5.
        var last = 2 * high + 5;
        for (var index = first; index <= last; index++)
            chunks[index] = 0L;
        for (var index = first; index < last; index++)
        {
            var product = (ulong)width * squares[index];
            chunks[index] += (long)(uint)product;
            chunks[index + 1] += (long)(product >> 32);
        }

        // A value of chunk high reaches the two parts above it.
        var sumLast = high + 2;
        for (var left = low; left <= sumLast; left++)
        {
            // Each product of two different parts counts twice.
            var times = 1L;
            for (var right = left; right <= sumLast; right++)
            {
                var product = (ulong)sum[left] * sum[right];
                chunks[left + right] -= times * (long)(uint)product;
                chunks[left + right + 1] -= times * (long)(product >> 32);
                times = 2L;
            }
        }

        Load(chunks, first, last, numerator);
        // The carry goes one part further; the unit of a product is 2^-298.
        return Round(numerator, first, last + 1, -298, divisors, quotient, false, IsStandardDeviation(statistic), half);
    }

    // Carries chunks first .. last into parts first .. last + 1, the magnitude of the number they make; true when it is
    // negative. The chunks below first are zero.
    private static bool Load(long* chunks, int first, int last, uint* parts)
    {
        var carry = 0L;
        for (var index = first; index <= last; index++)
        {
            var current = chunks[index] + carry;
            parts[index] = (uint)current;
            carry = current >> 32;
        }

        parts[last + 1] = (uint)carry;
        if (carry >= 0L)
            return false;
        var borrow = 1UL;
        // The carry goes one part further.
        var carryLast = last + 1;
        for (var index = first; index <= carryLast; index++)
        {
            var current = (ulong)~parts[index] + borrow;
            parts[index] = (uint)current;
            borrow = current >> 32;
        }

        return true;
    }

    private static ulong ExtractRoundedSignificand(ulong upper, ulong lower, int drop, bool sticky)
    {
        var kept = 0UL;
        var position = drop - 1;
        var roundBit = false;
        if (drop < 64)
        {
            MathBlockTrace.RecordBranch(178);
            kept = (lower >> drop) | (upper << (64 - drop));
            roundBit = ((lower >> position) & 1UL) != 0UL;
            sticky = sticky || (lower & ((1UL << position) - 1UL)) != 0UL;
        }
        else if (drop == 64)
        {
            MathBlockTrace.RecordBranch(179);
            kept = upper;
            roundBit = ((lower >> 63) & 1UL) != 0UL;
            sticky = sticky || (lower & ((1UL << 63) - 1UL)) != 0UL;
        }
        else if (drop < 128)
        {
            MathBlockTrace.RecordBranch(180);
            kept = upper >> (drop - 64);
            roundBit = ((upper >> (position - 64)) & 1UL) != 0UL;
            sticky = sticky || lower != 0UL || (upper & ((1UL << (position - 64)) - 1UL)) != 0UL;
        }
        else if (drop == 128)
        {
            MathBlockTrace.RecordBranch(181);
            roundBit = ((upper >> 63) & 1UL) != 0UL;
            sticky = sticky || lower != 0UL || (upper & ((1UL << 63) - 1UL)) != 0UL;
        }

        if (roundBit && (sticky || (kept & 1UL) != 0UL))
            kept += 1UL;
        return kept;
    }

    // The number in parts first .. last, in units of 2^unit, divided by both divisors and rounded once to the nearest
    // single, ties to even, subnormal and infinite results included. Four leading parts keep at least 35 bits of the
    // quotient after divisors below 2^62; the remainders and the parts below are the sticky bit. Two divisions one after
    // the other give the whole quotient of one division by the product.
    //
    // With root, the result is the 24-bit significand m with an even exponent, and *half is half of that exponent. Then the
    // variance is within a multiplier 1 +- 2^-24 and its root within 2^-25, under half a unit in the last place; the correctly
    // rounded root adds at most half a unit, and a subnormal deviation has half that error before its last rounding.
    private static float Round(uint* parts, int first, int last, int unit, uint* divisors, uint* quotient, bool negative, bool root, int* half)
    {
        var top = last;
        while (top >= first && parts[top] == 0U)
            top--;
        if (top < first)
            return 0.0f;
        // The four leading 32-bit parts.
        var start = top - 3;
        for (var index = 3; index >= 0; index--)
        {
            var source = start + index;
            quotient[index] = source >= first ? parts[source] : 0U;
        }

        var sticky = false;
        for (var index = first; index < start; index++)
            sticky = sticky || parts[index] != 0U;
        if (Divide(quotient, divisors))
            sticky = true;
        // The second divisor follows the four words of the first.
        if (Divide(quotient, divisors + 4))
            sticky = true;

        // The four words of the quotient, from the highest down.
        var upper = ((ulong)quotient[3] << 32) | quotient[2];
        var lower = ((ulong)quotient[1] << 32) | quotient[0];
        var length = upper != 0UL ? 64 + MathBlockBitCount.Length(upper) : MathBlockBitCount.Length(lower);
        var bottom = 32 * start + unit;
        // The significand of a single has 24 bits. The quotient has at least 35, so at least 11 are dropped.
        var drop = length - 24;
        // 2^-149 is the smallest subnormal single; the significand of a smaller value keeps fewer bits.
        if (!root && bottom + drop < -149)
        {
            MathBlockTrace.RecordBranch(177);
            drop = -149 - bottom;
        }

        var kept = ExtractRoundedSignificand(upper, lower, drop, sticky);
        var exponent = bottom + drop;
        if (root)
        {
            if ((exponent & 1) != 0)
            {
                kept <<= 1;
                exponent -= 1;
            }

            *half = exponent / 2;
            return (float)(uint)kept;
        }

        // 149 is the exponent of the smallest subnormal single and 23 the width of its fraction.
        // The implicit bit of the significand raises the exponent field by one, a rounding carry by one more.
        var result = ((uint)(exponent + 149) << 23) + (uint)kept;
        // 2139095040 (0x7F800000) is the IEEE 754 single bit pattern of +Infinity, which a result beyond the singles saturates to.
        if (result >= 2139095040U)
        {
            MathBlockTrace.RecordBranch(182);
            result = 2139095040U;
        }

        if (negative)
            result |= 2147483648U;
        return System.BitConverter.Int32BitsToSingle((int)result);
    }

    // The words Divide takes for a divisor d from 1 to 2^31 - 1: d, the shift that sets its highest bit, the shifted divisor
    // and the reciprocal of that one, floor((2^64 - 1) / shifted) - 2^32.
    private static void Reciprocal(uint d, uint* words)
    {
        // The shift that brings the highest bit of a 32-bit divisor to bit 31.
        var shift = 32 - MathBlockBitCount.Length(d);
        var shifted = d << shift;
        words[0] = d;
        words[1] = (uint)shift;
        words[2] = shifted;
        // The fourth word of a divisor.
        words[3] = (uint)(~0UL / shifted - (1UL << 32));
    }

    // Divides the four-part number in place by the divisor of Reciprocal; true when a remainder is left. Each step divides
    // the rest and the next part of the shifted number by the shifted divisor with its reciprocal (Moller and Granlund,
    // "Improved division by invariant integers", 2011), so the device divides no 64-bit numbers here.
    private static bool Divide(uint* quotient, uint* words)
    {
        // A division by 1 changes nothing.
        if (words[0] == 1U)
        {
            MathBlockTrace.RecordSkip(183);
            return false;
        }
        var shift = (int)words[1];
        var divisor = words[2];
        // The fourth word of a divisor.
        var reciprocal = words[3];
        // The four parts, from the highest down.
        var rest = (uint)((ulong)quotient[3] >> (32 - shift));
        for (var index = 3; index >= 0; index--)
        {
            var pair = ((ulong)quotient[index] << 32) | (index > 0 ? quotient[index - 1] : 0U);
            var part = (uint)(pair >> (32 - shift));
            var estimate = (ulong)reciprocal * rest + (((ulong)rest << 32) | part);
            var digit = (uint)(estimate >> 32) + 1U;
            var next = part - digit * divisor;
            if (next > (uint)estimate)
            {
                digit -= 1U;
                next += divisor;
            }

            if (next >= divisor)
            {
                digit += 1U;
                next -= divisor;
            }

            quotient[index] = digit;
            rest = next;
        }

        return rest != 0U;
    }

    // root 2^half, in two factors that are both singles; only the second product can round.
    private static float Scale(float root, int half)
    {
        var first = half / 2;
        // 127 is the exponent bias and 23 the fraction width of IEEE 754 single.
        var lower = System.BitConverter.Int32BitsToSingle((127 + first) << 23);
        var upper = System.BitConverter.Int32BitsToSingle((127 + half - first) << 23);
        return root * lower * upper;
    }
}
