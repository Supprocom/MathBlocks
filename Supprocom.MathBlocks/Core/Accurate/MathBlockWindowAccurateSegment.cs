namespace Supprocom.MathBlocks;

// The window-accurate.* forms, one source for CoreCLR and the device: window sums, means and second moments in pairs of
// singles (a high and a low part). Plain static methods over pointers, with no FMA.
//
// The rows are taken in segments of w rows from row 0. The window that ends at row kw + i (0 <= i < w) is the suffix of
// segment k - 1 from its offset i + 1 and the prefix of segment k up to offset i. Both only add; nothing is ever
// subtracted out again. So a row reads its own window's values and no others (an infinity or NaN outside the window can't
// reach it), and nothing drifts. Its last bits depend on the window's values and on its end row modulo w, which fixes
// the order of the additions; rows removed after the end change no bit.
//
// The suffixes are built backwards, and only about 2 sqrt(w) of them are held: with c = ceil(sqrt(w)), one at every c-th
// offset from a first pass, and the c of the current run, rebuilt from the next held one by the same additions in the
// same order. A row costs about four pair additions at any width.
//
// Second moment: the values are taken as differences from x[kw], a value of every window that ends in segment k, exact
// as pairs. So kappa_d = 1 + (mean - x[kw])^2 / v_population is at most w (Samuelson), whatever the data's level.
// The differences are scaled by 2^-4, so that a square of one doesn't overflow while S2 = sum x^2 is finite.
//
// Guarantees (u = 2^-24; S the exact window sum, A the exact sum of the window's absolute values; v the exact window
// variance, population or sample):
// - sum: |sum^ - S| <= u |S| + 2 w u^2 A to first order: within 1 unit in the last place unless A / |S| exceeds about
//   2^23 / w.
// - mean: the same bound for S / w, with A / w.
// - variance: a window whose values all compare equal gives +0 exactly; otherwise |v^ - v| <= 2u v + 8 w (w + 3) u^2 v.
//   The first term is the two final roundings. The second bounds the pair steps, about (8 w + 24) u^2 S2_d, by
//   S2_d = kappa_d M <= w M. It is below 2u v up to w = 1,000, and grows with w^2 (worst case, not typical).
// - A sum, a mean or a variance whose partial sums overflow a single gives NaN, also when the result itself would fit.
//
// Which variance rows are computed: S2, S1^2 and S1^2 / w are 0 (S1 exactly 0) or within [2^-101, the largest single],
// S1^2 / w is at most 2^115, and M is at least 2^-101: roughly, windows of values between 4e-16 and 2e17 in magnitude.
// S1 = w x[kw] + D1 and S2 = M + S1^2 / w are formed for this test.
internal static unsafe class MathBlockWindowAccurateSegment
{
    internal const int Sum = 0;
    internal const int Mean = 1;
    internal const int Moment = 2;

    // The floats of one held state: the sum's pair; for the moment, the pairs of D1 and D2 and whether a value differs
    // from the anchor.
    private const int SumFields = 2;
    private const int MomentFields = 5;

    // The differences from the anchor are held at 2^-4 of their size; a square and M at 2^-8.
    private const float Shrink = 0.0625f;
    private const float Grow = 16.0f;
    private const float GrowSquare = 256.0f;

    // c = ceil(sqrt(width)): the spacing of the held suffixes, and the length of a rebuilt run.
    internal static int Chunk(int width)
    {
        var chunk = 1;
        while ((long)chunk * chunk < width)
            chunk++;
        return chunk;
    }

    // The scratch floats of one call: c held suffixes and a run of c.
    internal static long ScratchValues(int kind, int width) =>
        2L * Chunk(width) * (kind == Moment ? MomentFields : SumFields);

    // The rows of segment k (segment * width < count): rows[i] is the value of row segment * width + i, or NaN when the
    // row is not computed (before the first full window, or a moment outside the range). The scratch is taken with the
    // given stride.
    internal static void Run(
        float* x,
        int count,
        int width,
        int segment,
        int kind,
        float* scratch,
        int stride,
        float* rows)
    {
        var fields = kind == Moment ? MomentFields : SumFields;
        var chunk = Chunk(width);
        var begin = segment * width;
        var length = count - begin < width ? count - begin : width;
        var previous = begin - width;
        var anchor = x[begin];
        float* state = stackalloc float[MomentFields];
        float* suffix = stackalloc float[MomentFields];
        if (segment > 0)
        {
            Clear(state, fields);
            for (var offset = width - 1; offset > 0; offset--)
            {
                Add(state, kind, x[previous + offset], anchor);
                if (offset % chunk == 0)
                    Store(scratch, stride, fields, offset / chunk, state);
            }
        }

        Clear(state, fields);
        for (var row = 0; row < length; row++)
        {
            Add(state, kind, x[begin + row], anchor);
            var from = row + 1;
            if (segment == 0 && from < width)
            {
                rows[row] = System.BitConverter.Int32BitsToSingle(0x7fc00000);
                continue;
            }

            Clear(suffix, fields);
            if (from < width)
            {
                var first = from / chunk * chunk;
                if (from == 1 || from == first)
                {
                    // The run of held offsets that starts here, from the next held suffix down.
                    var top = width - first > chunk ? first + chunk : width;
                    if (top < width)
                        Load(scratch, stride, fields, top / chunk, suffix);
                    var lowest = first < 1 ? 1 : first;
                    for (var offset = top - 1; offset >= lowest; offset--)
                    {
                        Add(suffix, kind, x[previous + offset], anchor);
                        Store(scratch, stride, fields, chunk + offset - first, suffix);
                    }
                }

                Load(scratch, stride, fields, chunk + from - first, suffix);
            }

            rows[row] = Read(suffix, state, kind, width, anchor);
        }
    }

    private static void Clear(float* state, int fields)
    {
        for (var field = 0; field < fields; field++)
            state[field] = 0.0f;
    }

    private static void Store(float* scratch, int stride, int fields, int entry, float* state)
    {
        for (var field = 0; field < fields; field++)
            scratch[((long)entry * fields + field) * stride] = state[field];
    }

    private static void Load(float* scratch, int stride, int fields, int entry, float* state)
    {
        for (var field = 0; field < fields; field++)
            state[field] = scratch[((long)entry * fields + field) * stride];
    }

    private static void Add(float* state, int kind, float value, float anchor)
    {
        if (kind != Moment)
        {
            AddTerm(state, value, 0.0f);
            return;
        }

        float high = 0.0f;
        float low = 0.0f;
        TwoSum(value * Shrink, -anchor * Shrink, &high, &low);
        float square = 0.0f;
        float error = 0.0f;
        TwoProduct(high, high, &square, &error);
        AddTerm(state, high, low);
        AddTerm(state + 2, square, error + (high + high) * low);
        if (value != anchor)
            state[4] = 1.0f;
    }

    // (h, l) + (high, low) for a small term pair: the high parts exactly, the low parts rounded, then renormalized.
    private static void AddTerm(float* pair, float high, float low)
    {
        float sum = 0.0f;
        float error = 0.0f;
        TwoSum(pair[0], high, &sum, &error);
        TwoSum(sum, pair[1] + low + error, pair, pair + 1);
    }

    // The value of the window made of the two states: the sum, the mean or the second moment M.
    private static float Read(float* suffix, float* prefix, int kind, int width, float anchor)
    {
        float high = 0.0f;
        float low = 0.0f;
        AddPairs(suffix[0], suffix[1], prefix[0], prefix[1], &high, &low);
        if (kind == Sum)
            return high;
        if (kind == Mean)
        {
            // Dekker's split overflows above about 2^115, so a huge sum is divided at 2^-32 of its size.
            var huge = System.BitConverter.Int32BitsToSingle(227 << 23);
            var scale = high > huge || high < -huge ? System.BitConverter.Int32BitsToSingle(95 << 23) : 1.0f;
            float quotient = 0.0f;
            float rest = 0.0f;
            DivideByInteger(high * scale, low * scale, width, &quotient, &rest);
            return quotient / scale;
        }

        if (suffix[4] == 0.0f && prefix[4] == 0.0f)
            return 0.0f;
        float secondHigh = 0.0f;
        float secondLow = 0.0f;
        AddPairs(suffix[2], suffix[3], prefix[2], prefix[3], &secondHigh, &secondLow);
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
        float momentHigh = 0.0f;
        float momentLow = 0.0f;
        AddPairs(secondHigh, secondLow, -squareHigh, -squareLow, &momentHigh, &momentLow);
        var moment = momentHigh * GrowSquare;

        // The range test, on S1 and S2 of the values themselves.
        float levelHigh = 0.0f;
        float levelLow = 0.0f;
        TwoProduct(anchor, width, &levelHigh, &levelLow);
        float totalHigh = 0.0f;
        float totalLow = 0.0f;
        AddPairs(levelHigh, levelLow, high * Grow, low * Grow, &totalHigh, &totalLow);
        var square = totalHigh * totalHigh;
        var ratio = square / width;
        var second = moment + ratio;
        var smallest = System.BitConverter.Int32BitsToSingle(26 << 23);
        var largest = System.BitConverter.Int32BitsToSingle(0x7f7fffff);
        if (!(moment >= smallest) ||
            !(second >= smallest && second <= largest) ||
            !(square == 0.0f && totalHigh == 0.0f || square >= smallest && square <= largest) ||
            !(ratio == 0.0f || ratio >= smallest && ratio <= System.BitConverter.Int32BitsToSingle(242 << 23)))
            return System.BitConverter.Int32BitsToSingle(0x7fc00000);
        return moment;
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
    private static void AddPairs(float ah, float al, float bh, float bl, float* high, float* low)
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
        TwoSum(vh, tl + vl, high, low);
    }

    // (h + l) / w for an integer w >= 1: the quotient's high part, then the exact remainder h - q w plus l, over w.
    private static void DivideByInteger(float h, float l, int width, float* qh, float* ql)
    {
        var divisor = (float)width;
        var quotient = h / divisor;
        float p = 0.0f;
        float e = 0.0f;
        TwoProduct(quotient, divisor, &p, &e);
        TwoSum(quotient, ((h - p) - e + l) / divisor, qh, ql);
    }
}
