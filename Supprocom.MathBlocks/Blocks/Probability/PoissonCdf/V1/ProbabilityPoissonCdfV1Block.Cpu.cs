namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    // UGG override: UGG7001
    // Why: the natural exponent below which a single Poisson term rounds to zero.
    private const float NegligibleExponent = -104f;

    /// <summary>Computes the <c>probability.poisson-cdf@1</c> mathematical operation.</summary>
    public static float PoissonCdf(float rate, int count)
    {
        // The sum of the terms 0..count in index order. A term whose exponent is below -104 is exactly +0.0 (Math.Exp
        // underflows below -103.98), and adding +0.0 leaves the sum unchanged, so those terms are skipped: the exponent
        // rises with the index up to the rate and falls after it. The exponent expression is PoissonPmf's.
        if (rate == 0f)
            return 1f;
        // The sum to a negative count has no terms; a negative or non-finite rate has no value.
        if (count < 0)
            return 0f;
        if (!float.IsFinite(rate) || rate < 0f)
            return float.NaN;
        var logRate = MathBlockScalar.NaturalLogarithm(rate);
        float Exponent(long index) => -rate + index * logRate - MathBlockProbability.LogGamma(index + 1f);
        var peak = rate < count ? (int)rate : count;
        if (Exponent(peak) < NegligibleExponent)
            return 0f;
        var first = 0;
        var high = peak;
        while (first < high)
        {
            var middle = first + (high - first) / 2;
            if (Exponent(middle) >= NegligibleExponent)
                high = middle;
            else
                first = middle + 1;
        }

        var sum = 0f;
        // A 64-bit counter, as on the device.
        for (long index = first; index <= count; index++)
        {
            var exponent = Exponent(index);
            if (index > rate && exponent < NegligibleExponent)
                break;
            // Past the peak the terms only fall, so once one leaves the sum unchanged every later one does too.
            var nextSum = sum + MathBlockScalar.Exponential(exponent);
            if (index > rate && nextSum == sum)
                break;
            sum = nextSum;
        }

        return sum;
    }
}
