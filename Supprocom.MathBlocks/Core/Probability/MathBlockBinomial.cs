namespace Supprocom.MathBlocks;

// The binomial coefficient and the ballot count at a fixed cost, one source for CoreCLR and the card.
//
// A coefficient below 2^32 with the smaller choice count at most 16 is the exact integer product of sixteen steps, which
// holds every coefficient below 2^23. Every other one is sqrt(n / (2 pi k m)) exp(E + S(n) - S(k) - S(m)), m = n - k,
// E = k ln(n / k) + m ln(n / m) carried as a pair of floats, S the Stirling correction.
internal static unsafe class MathBlockBinomial
{
    public static float Coefficient(long n, int k)
    {
        if (k < 0 || k > n)
            return 0.0f;
        int smaller = k > n - k ? (int)(n - k) : k;
        float estimate = Estimate(n, smaller);
        ulong exact = Product(n, smaller);
        return IsExact(smaller, estimate) ? (float)exact : estimate;
    }

    // (p - q) / (p + q) C(p + q, q) for p > q >= 0, with the sum in 64 bits.
    public static float Ballot(int leading, int trailing)
    {
        long total = (long)leading + trailing;
        float ratio = (float)(leading - trailing) / (float)total;
        if (trailing < 0 || leading <= trailing)
            return ratio * Coefficient(total, trailing);
        float estimate = Estimate(total, trailing);
        // The exact coefficient times the lead is a multiple of the total, and below 2^64.
        ulong exact = Product(total, trailing) * (ulong)(leading - trailing) / (ulong)total;
        return IsExact(trailing, estimate) ? (float)exact : ratio * estimate;
    }

    // The error of product = a * b.
    public static float ProductError(float a, float b, float product)
    {
        // UGG override: UGG7001
        // Why: -4096 keeps the upper half of a float's significand, whose products are exact.
        float aHigh = System.BitConverter.Int32BitsToSingle(System.BitConverter.SingleToInt32Bits(a) & -4096);
        float bHigh = System.BitConverter.Int32BitsToSingle(System.BitConverter.SingleToInt32Bits(b) & -4096);
        float aLow = a - aHigh;
        float bLow = b - bHigh;
        return (((aHigh * bHigh - product) + aHigh * bLow) + aLow * bHigh) + aLow * bLow;
    }

    private static bool IsExact(int smaller, float estimate)
    {
        // UGG override: UGG7001
        // Why: sixteen steps give C(n, k) exactly in 64 bits while it is below 2^32.
        return smaller <= 16 && estimate < 4294967296.0f;
    }

    // C(n, k) for k <= 16 in sixteen steps: after step i <= k the value is C(n - k + i, i), so each division is exact, and
    // from there on a step multiplies and divides by the same number. Meaningless, and unused, where the value does not fit.
    private static ulong Product(long n, int k)
    {
        ulong value = 1ul;
        // UGG override: UGG7001
        // Why: sixteen steps for every argument.
        for (int index = 1; index <= 16; index++)
        {
            ulong factor = index <= k ? (ulong)(n - k + index) : (ulong)index;
            value = value * factor / (ulong)index;
        }

        return value;
    }

    // The formula, for 0 <= k <= n - k. Choice count 0, whose value the exact product gives, runs it with other numbers.
    private static float Estimate(long n, int k)
    {
        // UGG override: UGG7001
        // Why: the logarithms take positive numbers; 2 and 1 stand in where the value comes from the exact product.
        long size = n < 2L ? 2L : n;
        // UGG override: UGG7001
        // Why: as above.
        long chosen = k < 1 ? 1L : k;
        long rest = size - chosen;
        float sizeHigh = (float)size;
        float chosenHigh = (float)chosen;
        float restHigh = (float)rest;
        float sizeLow = (float)(size - (long)sizeHigh);
        float chosenLow = (float)(chosen - (long)chosenHigh);
        float restLow = (float)(rest - (long)restHigh);

        float firstLogLow;
        float firstLog = MathBlockProbabilityCalls.LogarithmPair(sizeHigh, sizeLow, chosenHigh, chosenLow, &firstLogLow);
        float secondLogLow;
        float secondLog = MathBlockProbabilityCalls.LogarithmPair(sizeHigh, sizeLow, restHigh, restLow, &secondLogLow);
        float first = chosenHigh * firstLog;
        float firstError = ProductError(chosenHigh, firstLog, first) + chosenHigh * firstLogLow + chosenLow * firstLog;
        float second = restHigh * secondLog;
        float secondError = ProductError(restHigh, secondLog, second) + restHigh * secondLogLow + restLow * secondLog;
        float correction = MathBlockStirling.Whole(size) - MathBlockStirling.Whole(chosen) - MathBlockStirling.Whole(rest);

        float sum = first + second;
        float added = sum - first;
        float low = (first - (sum - added)) + (second - added) + (firstError + secondError) + correction;
        float high = sum + low;
        low -= high - sum;

        // Every exponent above 130 is +Infinity; above 64 a factor 2^64 is taken out, so that the exponential stays finite
        // where the square root brings the product back into range.
        // UGG override: UGG7001
        // Why: e^130 times the smallest factor of the square root, above 1e-5, is above every float.
        bool beyond = high > 130.0f;
        high = beyond ? 130.0f : high;
        low = beyond ? 0.0f : low;
        // UGG override: UGG7001
        // Why: 64 is the binary exponent taken out; 64 times the high part of ln 2 is exact.
        bool large = high > 64.0f;
        float reduced = large ? high - 44.359375f : high;
        float lowered = large ? low - 0.0020445557f : low;
        high = reduced + lowered;
        low = lowered - (high - reduced);
        float scale = large ? 1.8446744e19f : 1.0f;

        float value = MathBlockProbabilityCalls.Exponential(high);
        value += value * low;
        value *= MathBlockProbabilityCalls.SquareRoot(sizeHigh / chosenHigh / (6.2831855f * restHigh));
        return value * scale;
    }
}
