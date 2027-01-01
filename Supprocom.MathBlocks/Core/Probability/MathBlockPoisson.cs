namespace Supprocom.MathBlocks;

// The Poisson probability and distribution function at a fixed cost, one source for CoreCLR and the card.
internal static unsafe class MathBlockPoisson
{
    // The probability of count at the given rate:
    // exp(-S(n) - n LogGap((rate - n) / n)) / sqrt(2 pi n), S the Stirling correction; exp(-rate) at count 0.
    public static float Probability(float rate, int count)
    {
        if (rate == 0.0f)
            return count == 0 ? 1.0f : 0.0f;
        // A negative or non-finite rate and a negative count have no value.
        // UGG override: UGG7001
        // Why: 3.40282347e38 is the largest finite float.
        if (!(rate > 0.0f && rate <= 3.40282347e38f) || count < 0)
            return System.BitConverter.Int32BitsToSingle(0x7fc00000);
        // Count 0 runs the same steps with 1 in place of the count, and the choice below leaves them out.
        int positive = count == 0 ? 1 : count;
        float n = positive;
        float exponent = -MathBlockStirling.Whole(positive) - n * MathBlockStirling.LogGap((rate - n) / n, rate / n);
        float value = MathBlockProbabilityCalls.Exponential(exponent) / MathBlockProbabilityCalls.SquareRoot(6.2831855f * n);
        return count == 0 ? MathBlockProbabilityCalls.Exponential(-rate) : value;
    }

    // The probability of at most count. With p the probability of count, n the count and L the rate, the sum is p J above the
    // rate's side (L > n) and 1 - p J otherwise, J an integral taken with twelve Gauss-Legendre points. In t = v / L the
    // exponent is -|L - n| t - n LogGap(t) for L > n and the same with -t in LogGap for L <= n, and the range ends where it
    // reaches -17.
    public static float Distribution(float rate, int count)
    {
        if (rate == 0.0f)
            return 1.0f;
        // The sum to a negative count has no terms; a negative or non-finite rate has no value.
        if (count < 0)
            return 0.0f;
        // UGG override: UGG7001
        // Why: 3.40282347e38 is the largest finite float.
        if (!(rate > 0.0f && rate <= 3.40282347e38f))
            return System.BitConverter.Int32BitsToSingle(0x7fc00000);

        System.ReadOnlySpan<float> points = stackalloc float[12]
        {
            0.0092196828f, 0.047941372f, 0.115048663f, 0.206341028f, 0.316084236f, 0.437383294f,
            0.562616706f, 0.683915734f, 0.793658972f, 0.884951353f, 0.952058613f, 0.990780294f
        };
        System.ReadOnlySpan<float> weights = stackalloc float[12]
        {
            0.023587668f, 0.053469662f, 0.080039166f, 0.101583712f, 0.116746269f, 0.124573521f,
            0.124573521f, 0.116746269f, 0.101583712f, 0.080039166f, 0.053469662f, 0.023587668f
        };

        float p = Probability(rate, count);
        float n = count;
        bool upper = rate > n;
        float distance = upper ? rate - n : n - rate;
        // The smaller root of distance t + n t^2 / 2 = 17.
        // UGG override: UGG7001
        // Why: 34 is twice the 17 at which the range ends.
        float end = 34.0f / (distance + MathBlockProbabilityCalls.SquareRoot(distance * distance + 34.0f * n));
        if (upper)
        {
            // The exponent is convex, so one Newton step puts the end beyond the true one.
            float reached = distance * end + n * MathBlockStirling.LogGap(end, 1.0f + end);
            end += (17.0f - reached) / (distance + n * (end / (1.0f + end)));
        }
        else
        {
            end = end < 1.0f ? end : 1.0f;
        }

        float sum = 0.0f;
        // UGG override: UGG7001
        // Why: the twelve points of the rule.
        for (int index = 0; index < 12; index++)
        {
            float t = end * points[index];
            float signed = upper ? t : -t;
            float exponent = -(distance * t) - n * MathBlockStirling.LogGap(signed, 1.0f + signed);
            sum += weights[index] * MathBlockProbabilityCalls.Exponential(exponent);
        }

        float tail = p * (rate * end) * sum;
        // At count 0 the sum is its one term.
        return count == 0 ? p : upper ? tail : 1.0f - tail;
    }
}
