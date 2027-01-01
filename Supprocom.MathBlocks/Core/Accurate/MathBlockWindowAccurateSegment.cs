namespace Supprocom.MathBlocks;

// The window-accurate.* forms, one source for CoreCLR and the device: exact window sums for the sum and the mean, and
// second moments in groups of singles. Plain static methods over pointers, with no FMA.
//
// The rows are taken in segments of w rows from row 0. The window that ends at row kw + i (0 <= i < w) is the suffix of
// segment k - 1 from its offset i + 1 and the prefix of segment k up to offset i. Both only add; nothing is ever
// subtracted out again. So a row reads its own window's values and no others (an infinity or NaN outside the window can't
// reach it), and nothing drifts.
//
// The suffixes are built backwards, and only about 2 sqrt(w) of them are held: with c = ceil(sqrt(w)), one at every c-th
// offset from a first pass, and the c of the current run, rebuilt from the next held one by the same additions in the
// same order. A row costs about four additions of a state at any width.
//
// Sum and mean: the sum is a whole number of ten 32-bit parts in two's complement, in units of 2^-149. Every finite
// single is a multiple of that unit below 2^128 (277 bits), and 2^31 of them with a sign fit in 320 bits, so every
// partial sum is exact and none overflows. The sum is that number, and the mean that number divided by w by long
// division, rounded once to the nearest single, ties to even: correctly rounded, the same bits whatever the row number.
// A sum beyond the singles is infinite. A window that holds an infinity or NaN gives NaN.
//
// Variance: a window whose values all compare equal gives +0 exactly. Otherwise the values are taken as differences
// d = x - x[kw] from a value of every window that ends in segment k, exact as pairs, and scaled by the power of two 2^-p,
// p = max(4, the exponent of x[kw]). With |x[kw]| < 32, sum (d 2^-4)^2 is finite while S2 = sum x^2 is; above that,
// |x[kw] 2^-p| < 2, so (d 2^-p)^2 <= 2 (x 2^-p)^2 + 8. So no square overflows while S2 is finite. The results are scaled
// back exactly. D1 = sum d and D2 = sum d^2 are held in three singles each, renormalized after every term. M = D2 - D1^2 / w is evaluated in pair
// arithmetic, divided by w (population) or w - 1 (sample) as a pair and rounded once. The last bits can depend on the row
// number modulo w, which fixes x[kw] and the order of the additions.
//
// Bound (u = 2^-24, v the exact window variance, kappa_d = 1 + (mean - x[kw])^2 / v_population, at most w by
// Samuelson): |v^ - v| <= u v + 32 u^2 kappa_d v + 2^-139, for w <= 2^19. With S2 = sum d^2 = kappa_d M, in units of
// u^2 S2: each square is held as p + (e + 2 h l) with d = h + l, p + e = h^2, which omits l^2 and rounds twice (6);
// D2 rounded from three singles to a pair (1); D1^2 / w: D1 rounded to a pair and squared (2), the pair division by w
// (4) and the pair product by D1 (8), times D1^2 / w <= S2; the pair subtraction (Joldes, Muller and Popescu, ACM TOMS
// 44(2), 2017, Algorithm 6: 3, of M <= S2); the renormalized three-single sums add at most 12 w u^3 S2, below 1.
// That is 25; the pair division of M adds 4 u^2 v, and the single rounding u v. 32 covers the products of these.
// The 2^-139 is for the error terms that underflow where p = 4. Where p > 4, a small value beside x[kw] can fall below the
// normal range when scaled: a window that is not constant then has a difference of at least 2^-25 |x[kw]|, so
// v >= x[kw]^2 2^-51 / w, and all the underflows together are below u^2 v, which the 32 also covers. Since kappa_d <= w,
// the whole is at most 2 u v for w <= 2^19 and v >= 2^-115.
//
// Which variance rows are computed: S2, S1^2 and S1^2 / w (S = the values themselves) are 0 (S1 exactly 0) or within
// [2^-101, the largest single], S1^2 / w is at most 2^115, and M is at least 2^-101: roughly, windows of values between
// 4e-16 and 2e17 in magnitude. S1 = w x[kw] + D1 and S2 = M + S1^2 / w are formed for this test.
internal static unsafe class MathBlockWindowAccurateSegment
{
    internal const int Sum = 0;
    internal const int Mean = 1;
    internal const int Moment = 2;

    // UGG override: UGG7001
    // Why: ten 32-bit two's-complement words hold 320 bits, enough for 2^31 finite singles scaled to 2^-149 without overflow.
    private const int Parts = 10;
    // UGG override: UGG7001
    // Why: one held sum state is eleven 4-byte words: the ten sum parts plus the count of non-finite values.
    private const int SumFields = 11;
    // UGG override: UGG7001
    // Why: one held moment state is seven 4-byte words: three singles each for D1 and D2 plus whether a value differs from the anchor.
    private const int MomentFields = 7;

    // UGG override: UGG7001
    // Why: 2^4 is the smallest power-of-two difference divisor that keeps sum (d * 2^-4)^2 finite when sum x^2 is finite for |anchor| < 32.
    private const int SmallestShift = 4;
    // UGG override: UGG7001
    // Why: 2^126 is the largest power-of-two difference divisor that stays a normal IEEE single with a finite reciprocal.
    private const int LargestShift = 126;

    // c = ceil(sqrt(width)): the spacing of the held suffixes, and the length of a rebuilt run.
    internal static int Chunk(int width)
    {
        var chunk = 1;
        while ((long)chunk * chunk < width)
            chunk++;
        return chunk;
    }

    // The scratch words of one call: c held suffixes and a run of c.
    internal static long ScratchValues(int kind, int width) =>
        2L * Chunk(width) * (kind == Moment ? MomentFields : SumFields);

    // The rows at offsets from .. to - 1 of segment k (segment * width < count), as far as the segment reaches: rows[i]
    // is the value of row segment * width + i, and no other entry is written. It is NaN when the row is not computed and
    // infinite when the sum or mean is beyond the singles. divisor is the variance's w or w - 1. The scratch is taken
    // with the given stride. A row's bits do not depend on the range; ranges that start at a multiple of Chunk(width)
    // minus 1 build each run of held suffixes once.
    internal static void Run(
        float* x,
        int count,
        int width,
        int segment,
        int from,
        int to,
        int kind,
        int divisor,
        float* scratch,
        int stride,
        float* rows)
    {
        var length = count - segment * width < width ? count - segment * width : width;
        var end = to < length ? to : length;
        if (kind == Moment)
            Moments(x, width, segment, from, end, divisor, scratch, stride, rows);
        else
            Sums(x, width, segment, from, end, kind == Mean ? width : 1, scratch, stride, rows);
    }

    private static void Sums(
        float* x,
        int width,
        int segment,
        int from,
        int to,
        int divisor,
        float* scratch,
        int stride,
        float* rows)
    {
        var chunk = Chunk(width);
        var begin = segment * width;
        var previous = begin - width;
        // UGG override: UGG4002
        // Why: the caller-allocated scratch buffer holds 32-bit words reinterpreted from float* to uint* for exact integer sum state in pointer code.
        var held = (uint*)scratch;
        // UGG override: UGG7001
        // Why: fixed layout size matching SumFields (ten 32-bit sum words plus the non-finite count word), kept as a literal for CUDA translation.
        uint* state = stackalloc uint[11];
        // UGG override: UGG7001
        // Why: fixed layout size matching SumFields (ten 32-bit sum words plus the non-finite count word), kept as a literal for CUDA translation.
        uint* suffix = stackalloc uint[11];
        if (segment > 0)
        {
            // Only the held suffixes that these rows read are stored: those from lowest to highest.
            var lowest = (long)((from + 1) / chunk + 1) * chunk;
            var highest = (long)(to / chunk + 1) * chunk;
            ClearParts(state);
            for (var offset = width - 1; offset >= lowest; offset--)
            {
                AddValue(state, x[previous + offset]);
                if (offset % chunk == 0 && offset <= highest)
                    StoreParts(held, stride, offset / chunk, state);
            }
        }

        ClearParts(state);
        for (var row = 0; row < to; row++)
        {
            AddValue(state, x[begin + row]);
            if (row < from)
                continue;
            var next = row + 1;
            if (segment == 0 && next < width)
            {
                rows[row] = System.BitConverter.Int32BitsToSingle(0x7fc00000);
                continue;
            }

            ClearParts(suffix);
            if (next < width)
            {
                var first = next / chunk * chunk;
                if (row == from || next == first)
                {
                    // The run of held offsets that holds this one, from the next held suffix down.
                    var top = width - first > chunk ? first + chunk : width;
                    if (top < width)
                        LoadParts(held, stride, top / chunk, suffix);
                    // UGG override: UGG7001
                    // Why: offset 0 of the previous segment is never part of a window ending in this segment, so rebuilding stops at 1.
                    var lowest = first < 1 ? 1 : first;
                    for (var offset = top - 1; offset >= lowest; offset--)
                    {
                        AddValue(suffix, x[previous + offset]);
                        StoreParts(held, stride, chunk + offset - first, suffix);
                    }
                }

                LoadParts(held, stride, chunk + next - first, suffix);
            }

            AddParts(suffix, state);
            rows[row] = suffix[Parts] == 0U ? Round(suffix, divisor) : System.BitConverter.Int32BitsToSingle(0x7fc00000);
        }
    }

    private static void Moments(
        float* x,
        int width,
        int segment,
        int from,
        int to,
        int divisor,
        float* scratch,
        int stride,
        float* rows)
    {
        var chunk = Chunk(width);
        var begin = segment * width;
        var previous = begin - width;
        var anchor = x[begin];
        var shift = Shift(anchor);
        var shrink = System.BitConverter.Int32BitsToSingle((127 - shift) << 23);
        // UGG override: UGG7001
        // Why: fixed layout size matching MomentFields (three singles each for D1 and D2 plus the non-constant flag), kept as a literal for CUDA translation.
        float* state = stackalloc float[7];
        // UGG override: UGG7001
        // Why: fixed layout size matching MomentFields (three singles each for D1 and D2 plus the non-constant flag), kept as a literal for CUDA translation.
        float* suffix = stackalloc float[7];
        if (segment > 0)
        {
            // Only the held suffixes that these rows read are stored: those from lowest to highest.
            var lowest = (long)((from + 1) / chunk + 1) * chunk;
            var highest = (long)(to / chunk + 1) * chunk;
            Clear(state);
            for (var offset = width - 1; offset >= lowest; offset--)
            {
                Add(state, x[previous + offset], anchor, shrink);
                if (offset % chunk == 0 && offset <= highest)
                    Store(scratch, stride, offset / chunk, state);
            }
        }

        Clear(state);
        for (var row = 0; row < to; row++)
        {
            Add(state, x[begin + row], anchor, shrink);
            if (row < from)
                continue;
            var next = row + 1;
            if (segment == 0 && next < width)
            {
                rows[row] = System.BitConverter.Int32BitsToSingle(0x7fc00000);
                continue;
            }

            Clear(suffix);
            if (next < width)
            {
                var first = next / chunk * chunk;
                if (row == from || next == first)
                {
                    var top = width - first > chunk ? first + chunk : width;
                    if (top < width)
                        Load(scratch, stride, top / chunk, suffix);
                    // UGG override: UGG7001
                    // Why: offset 0 of the previous segment is never part of a window ending in this segment, so rebuilding stops at 1.
                    var lowest = first < 1 ? 1 : first;
                    for (var offset = top - 1; offset >= lowest; offset--)
                    {
                        Add(suffix, x[previous + offset], anchor, shrink);
                        Store(scratch, stride, chunk + offset - first, suffix);
                    }
                }

                Load(scratch, stride, chunk + next - first, suffix);
            }

            rows[row] = Read(suffix, state, width, divisor, anchor, shift);
        }
    }

    private static void ClearParts(uint* state)
    {
        for (var field = 0; field < SumFields; field++)
            state[field] = 0U;
    }

    private static void StoreParts(uint* held, int stride, int entry, uint* state)
    {
        for (var field = 0; field < SumFields; field++)
            held[((long)entry * SumFields + field) * stride] = state[field];
    }

    private static void LoadParts(uint* held, int stride, int entry, uint* state)
    {
        for (var field = 0; field < SumFields; field++)
            state[field] = held[((long)entry * SumFields + field) * stride];
    }

    // Adds a single exactly: its 24 bits, shifted, lie in two parts; the carry, or for a negative value the borrow of
    // the two's complement, runs through all parts. No early exit, so all device threads stay in step.
    private static void AddValue(uint* state, float value)
    {
        var bits = System.BitConverter.SingleToInt32Bits(value);
        var biased = (bits >> 23) & 255;
        // UGG override: UGG7001
        // Why: 8388607 (0x7FFFFF) is the 23-bit IEEE 754 single fraction mask.
        var significand = (uint)(bits & 8388607);
        if (biased != 0)
            significand |= 8388608U;
        // UGG override: UGG7001
        // Why: biased exponent 255 (0xFF) is the IEEE 754 single encoding for infinity and NaN.
        if (biased == 255)
        {
            significand = 0U;
            state[Parts] += 1U;
        }

        var shift = biased == 0 ? 0 : biased - 1;
        var part = shift >> 5;
        var wide = (ulong)significand << (shift & 31);
        var low = (uint)wide;
        var high = (uint)(wide >> 32);
        var negative = bits < 0;
        var carry = negative ? 1UL : 0UL;
        for (var index = 0; index < Parts; index++)
        {
            var term = index == part ? low : (index == part + 1 ? high : 0U);
            if (negative)
                term = ~term;
            var sum = (ulong)state[index] + term + carry;
            state[index] = (uint)sum;
            carry = sum >> 32;
        }
    }

    private static void AddParts(uint* state, uint* other)
    {
        var carry = 0UL;
        for (var index = 0; index < Parts; index++)
        {
            var sum = (ulong)state[index] + other[index] + carry;
            state[index] = (uint)sum;
            carry = sum >> 32;
        }

        state[Parts] += other[Parts];
    }

    // The exact number divided by divisor, rounded to the nearest single, ties to even. The long division takes the
    // leading three parts, at least 65 bits; the remainder and the parts below are the sticky bit.
    private static float Round(uint* state, int divisor)
    {
        // UGG override: UGG7001
        // Why: fixed layout size matching Parts (ten 32-bit magnitude words), kept as a literal for CUDA translation.
        uint* magnitude = stackalloc uint[10];
        var negative = (state[Parts - 1] >> 31) != 0U;
        var carry = negative ? 1UL : 0UL;
        var leading = 0;
        for (var index = 0; index < Parts; index++)
        {
            var sum = (ulong)(negative ? ~state[index] : state[index]) + carry;
            magnitude[index] = (uint)sum;
            carry = sum >> 32;
            if (magnitude[index] != 0U)
                leading = index;
        }

        // UGG override: UGG7001
        // Why: long division reads the three leading 32-bit words (start through start + 2) so at least 65 bits remain.
        var start = leading > 2 ? leading - 2 : 0;
        // UGG override: UGG7001
        // Why: fixed buffer for the three 32-bit quotient words from the leading three magnitude words, kept as a literal for CUDA translation.
        uint* quotient = stackalloc uint[3];
        var leftover = 0UL;
        var top = -1;
        for (var index = 2; index >= 0; index--)
        {
            var current = (leftover << 32) | magnitude[start + index];
            quotient[index] = (uint)(current / (ulong)divisor);
            leftover = current % (ulong)divisor;
            if (quotient[index] != 0U && top < 0)
                top = index;
        }

        var sticky = leftover != 0UL;
        for (var index = 0; index < start; index++)
            sticky = sticky || magnitude[index] != 0U;
        var most = -1;
        if (top >= 0)
        {
            var word = quotient[top];
            most = 32 * top;
            // UGG override: UGG7001
            // Why: binary search over the 32 bit positions of quotient[top] halves the shift step (16, 8, 4, 2, 1) each iteration.
            for (var step = 16; step > 0; step >>= 1)
            {
                if ((word >> step) != 0U)
                {
                    word >>= step;
                    most += step;
                }
            }
        }

        uint result;
        // UGG override: UGG7001
        // Why: IEEE 754 single has 24 significand bits, so values below 2^24 units are exact without exponent extraction.
        if (most < 24)
        {
            // Below 2^24 units every whole number of units is a single, and its bits are that number.
            result = quotient[0];
            var twice = leftover << 1;
            if (twice > (ulong)divisor || (twice == (ulong)divisor && (result & 1U) != 0U))
                result += 1U;
        }
        else
        {
            var position = most - 23;
            var part = position >> 5;
            var pair = (ulong)quotient[part];
            // UGG override: UGG7001
            // Why: quotient has 3 words (indices 0..2), so quotient[part + 1] is only in bounds when part < 2.
            if (part < 2)
                pair |= (ulong)quotient[part + 1] << 32;
            // UGG override: UGG7001
            // Why: 16777215U (0xFFFFFF) keeps the 24-bit IEEE 754 single significand including its implicit leading bit.
            var significand = (uint)(pair >> (position & 31)) & 16777215U;
            var half = position - 1;
            var roundBit = (quotient[half >> 5] >> (half & 31)) & 1U;
            for (var index = 0; index < (half >> 5); index++)
                sticky = sticky || quotient[index] != 0U;
            sticky = sticky || (quotient[half >> 5] & ((1U << (half & 31)) - 1U)) != 0U;
            if (roundBit != 0U && (sticky || (significand & 1U) != 0U))
                significand += 1U;
            // The implicit bit of the significand raises the exponent field by one, a rounding carry by one more.
            result = ((uint)(most + 32 * start - 23) << 23) + significand;
        }

        // UGG override: UGG7001
        // Why: 2139095040U (0x7F800000) is the IEEE 754 single bit pattern for +Infinity, clamping overflowed sums.
        if (result >= 2139095040U)
            result = 2139095040U;
        if (negative)
            result |= 2147483648U;
        return System.BitConverter.Int32BitsToSingle((int)result);
    }

    private static void Clear(float* state)
    {
        for (var field = 0; field < MomentFields; field++)
            state[field] = 0.0f;
    }

    private static void Store(float* scratch, int stride, int entry, float* state)
    {
        for (var field = 0; field < MomentFields; field++)
            scratch[((long)entry * MomentFields + field) * stride] = state[field];
    }

    private static void Load(float* scratch, int stride, int entry, float* state)
    {
        for (var field = 0; field < MomentFields; field++)
            state[field] = scratch[((long)entry * MomentFields + field) * stride];
    }

    // p = max(4, the exponent of the anchor), at most 126; the anchor is finite in every row that is computed.
    private static int Shift(float anchor)
    {
        var exponent = ((System.BitConverter.SingleToInt32Bits(anchor) >> 23) & 255) - 127;
        if (exponent < SmallestShift)
            return SmallestShift;
        return exponent > LargestShift ? LargestShift : exponent;
    }

    private static void Add(float* state, float value, float anchor, float shrink)
    {
        float high = 0.0f;
        float low = 0.0f;
        TwoSum(value * shrink, -anchor * shrink, &high, &low);
        float square = 0.0f;
        float error = 0.0f;
        TwoProduct(high, high, &square, &error);
        AddTerm(state, high);
        AddTerm(state, low);
        AddTerm(state + 3, square);
        AddTerm(state + 3, error + (high + high) * low);
        if (value != anchor)
            state[6] = 1.0f;
    }

    // Adds a single to a number held in three singles and renormalizes; only the lowest addition rounds.
    private static void AddTerm(float* triple, float term)
    {
        float sum = 0.0f;
        float first = 0.0f;
        TwoSum(triple[0], term, &sum, &first);
        float middle = 0.0f;
        float second = 0.0f;
        TwoSum(triple[1], first, &middle, &second);
        var low = triple[2] + second;
        float rest = 0.0f;
        TwoSum(sum, middle, triple, &rest);
        TwoSum(rest, low, triple + 1, triple + 2);
    }

    // The variance of the window made of the two states.
    private static float Read(float* suffix, float* prefix, int width, int divisor, float anchor, int shift)
    {
        var none = System.BitConverter.Int32BitsToSingle(0x7fc00000);
        if (suffix[6] == 0.0f && prefix[6] == 0.0f)
            return divisor == 0 ? none : 0.0f;
        // UGG override: UGG7001
        // Why: each of D1 and D2 is held as a three-single expansion, so merging prefix into suffix adds 3 terms each.
        for (var term = 0; term < 3; term++)
        {
            AddTerm(suffix, prefix[term]);
            AddTerm(suffix + 3, prefix[3 + term]);
        }

        float high = 0.0f;
        float low = 0.0f;
        TwoSum(suffix[0], suffix[1] + suffix[2], &high, &low);
        float secondHigh = 0.0f;
        float secondLow = 0.0f;
        TwoSum(suffix[3], suffix[4] + suffix[5], &secondHigh, &secondLow);
        // D1^2 / w as (D1 / w) D1, which doesn't overflow while D2 is finite.
        float meanHigh = 0.0f;
        float meanLow = 0.0f;
        DivideByInteger(high, low, width, &meanHigh, &meanLow);
        float product = 0.0f;
        float error = 0.0f;
        TwoProduct(meanHigh, high, &product, &error);
        float squareHigh = 0.0f;
        float squareLow = 0.0f;
        TwoSum(product, error + meanHigh * low + meanLow * high, &squareHigh, &squareLow);
        float momentLow = 0.0f;
        var momentHigh = AddPairs(secondHigh, secondLow, -squareHigh, -squareLow, &momentLow);
        // 2^p, applied twice for M: 2^(2 p) alone may not be a single.
        var grow = System.BitConverter.Int32BitsToSingle((127 + shift) << 23);
        var moment = momentHigh * grow * grow;

        // The range test, on S1 and S2 of the values themselves.
        float levelHigh = 0.0f;
        float levelLow = 0.0f;
        TwoProduct(anchor, width, &levelHigh, &levelLow);
        float totalLow = 0.0f;
        var totalHigh = AddPairs(levelHigh, levelLow, high * grow, low * grow, &totalLow);
        var square = totalHigh * totalHigh;
        var ratio = square / width;
        var second = moment + ratio;
        var smallest = System.BitConverter.Int32BitsToSingle(26 << 23);
        var largest = System.BitConverter.Int32BitsToSingle(0x7f7fffff);
        if (divisor == 0 ||
            !(moment >= smallest) ||
            !(second >= smallest && second <= largest) ||
            !(square == 0.0f && totalHigh == 0.0f || square >= smallest && square <= largest) ||
            !(ratio == 0.0f || ratio >= smallest && ratio <= System.BitConverter.Int32BitsToSingle(242 << 23)))
            return none;
        float variance = 0.0f;
        float rest = 0.0f;
        DivideByInteger(moment, momentLow * grow * grow, divisor, &variance, &rest);
        return variance;
    }

    // Knuth's TwoSum: s = fl(a + b) and s + e = a + b exactly, for any finite a and b whose sum doesn't overflow.
    private static void TwoSum(float a, float b, float* s, float* e)
    {
        var sum = a + b;
        var bVirtual = sum - a;
        var aVirtual = sum - bVirtual;
        var error = (a - aVirtual) + (b - bVirtual);
        *s = sum;
        *e = error;
    }

    // Dekker's product: p = fl(a b) and p + e = a b exactly, barring overflow and underflow; 4097 = 2^12 + 1 splits.
    private static void TwoProduct(float a, float b, float* p, float* e)
    {
        var product = a * b;
        var c = 4097.0f * a;
        var aHigh = c - (c - a);
        var aLow = a - aHigh;
        c = 4097.0f * b;
        var bHigh = c - (c - b);
        var bLow = b - bHigh;
        *p = product;
        *e = ((aHigh * bHigh - product) + aHigh * bLow + aLow * bHigh) + aLow * bLow;
    }

    // The accurate addition of high-low pairs (Joldes, Muller and Popescu, ACM TOMS 44(2), 2017, Algorithm 6). The
    // result's high part is the single nearest the pair.
    private static float AddPairs(float ah, float al, float bh, float bl, float* low)
    {
        float sh = 0.0f;
        float sl = 0.0f;
        float th = 0.0f;
        float tl = 0.0f;
        TwoSum(ah, bh, &sh, &sl);
        TwoSum(al, bl, &th, &tl);
        float vh = 0.0f;
        float vl = 0.0f;
        TwoSum(sh, sl + th, &vh, &vl);
        float high = 0.0f;
        TwoSum(vh, tl + vl, &high, low);
        return high;
    }

    // (h + l) / w for an integer w >= 1: the quotient's high part, then the exact remainder h - q w plus l, over w.
    // Dekker's split overflows above about 2^115, so a huge h is divided at 2^-32 of its size.
    private static void DivideByInteger(float h, float l, int width, float* qh, float* ql)
    {
        var huge = System.BitConverter.Int32BitsToSingle(227 << 23);
        var scale = h > huge || h < -huge ? System.BitConverter.Int32BitsToSingle(95 << 23) : 1.0f;
        var divisor = (float)width;
        var scaled = h * scale;
        var quotient = scaled / divisor;
        float p = 0.0f;
        float e = 0.0f;
        TwoProduct(quotient, divisor, &p, &e);
        float high = 0.0f;
        float low = 0.0f;
        TwoSum(quotient, ((scaled - p) - e + l * scale) / divisor, &high, &low);
        *qh = high / scale;
        *ql = low / scale;
    }
}
