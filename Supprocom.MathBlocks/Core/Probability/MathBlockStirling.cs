namespace Supprocom.MathBlocks;

// The pieces of the fixed-cost probability functions, one source for CoreCLR and the card. The Stirling correction is
// S(n) = ln n! - ((n + 1/2) ln n - n + ln(2 pi) / 2). The two gaps are x - ln(1 + x) and e^u - 1 - u, each without
// cancellation near 0. Every function takes the same steps for every argument.
internal static unsafe class MathBlockStirling
{
    // S(count) for a whole count of at least 1: a table below 16, the asymptotic series from there on.
    public static float Whole(long count)
    {
        System.ReadOnlySpan<float> table = stackalloc float[16]
        {
            0.0f, 0.08106146753f, 0.04134069756f, 0.0276779253f, 0.02079067193f, 0.01664469205f, 0.01387612894f, 0.01189670991f,
            0.01041126531f, 0.009255462326f, 0.008330563083f, 0.007573675364f, 0.006942840293f, 0.006408994086f, 0.005951370113f,
            0.005554733332f
        };
        // UGG override: UGG7001
        // Why: 16 is the length of the table; from there on two terms of the series are exact to a float.
        return count < 16L ? table[(int)count] : Series((float)count);
    }

    // S(a) for a real a >= 1: S(a) = S(a + 1) + (a + 1/2) ln(1 + 1/a) - 1, eight times, then the series at a + 8. Every term
    // is positive, so nothing cancels.
    public static float Real(float a)
    {
        // UGG override: UGG7001
        // Why: eight steps lift every a >= 1 to where two terms of the series are exact to a float.
        float sum = Series(a + 8.0f);
        // UGG override: UGG7001
        // Why: the same eight steps.
        for (int step = 7; step >= 0; step--)
            sum += Step(a + step);
        return sum;
    }

    // x - ln(1 + x) for x >= -1; onePlus is 1 + x, which the caller may know better than the sum gives it.
    public static float LogGap(float x, float onePlus)
    {
        // UGG override: UGG7001
        // Why: below 0.3 in magnitude the series of atanh to the eleventh power is exact to a float; above it the difference is.
        if (System.MathF.Abs(x) < 0.3f)
        {
            // ln(1 + x) = 2 atanh(r) with r = x / (2 + x), and x - 2 r = r x.
            float r = x / (2.0f + x);
            float square = r * r;
            float series = square * (0.33333333f + square * (0.2f + square * (0.14285715f + square * (0.11111111f + square * 0.09090909f))));
            return r * x - 2.0f * r * series;
        }

        return x - MathBlockProbabilityCalls.Logarithm(onePlus);
    }

    // e^u - 1 - u.
    public static float ExponentialGap(float u)
    {
        // UGG override: UGG7001
        // Why: below 1 in magnitude the Taylor series to the tenth power is exact to a float; above it the difference is.
        if (System.MathF.Abs(u) < 1.0f)
        {
            return u * u * (0.5f + u * (0.16666667f + u * (0.041666668f + u * (0.0083333338f + u * (0.0013888889f +
                u * (0.00019841270f + u * (0.000024801588f + u * (0.0000027557319f + u * 0.00000027557319f))))))));
        }

        return (MathBlockProbabilityCalls.Exponential(u) - 1.0f) - u;
    }

    // 1/(12 n) - 1/(360 n^3).
    private static float Series(float n)
    {
        float r = 1.0f / n;
        return r * (0.083333336f - r * r * 0.0027777778f);
    }

    // S(b) - S(b + 1) = (b + 1/2) ln(1 + 1/b) - 1 = atanh(u) / u - 1 with u = 1 / (2 b + 1).
    private static float Step(float b)
    {
        float u = 1.0f / (2.0f * b + 1.0f);
        float square = u * u;
        return square * (0.33333333f + square * (0.2f + square * (0.14285715f + square * (0.11111111f + square * (0.09090909f +
            square * (0.07692308f + square * 0.06666667f))))));
    }
}
