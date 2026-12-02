namespace Supprocom.MathBlocks;

// Double-double arithmetic on pairs (high, low) of doubles, for the places where a double function needs more than one rounding: the quotient and
// the sum of two pairs, each rounded once. Built on MathBlockDoubleTranscendental.TwoSum and TwoProductError (Knuth, Dekker; no fused multiply-add),
// so the bits are the same on every route.
internal static class MathBlockDoubleParts
{
    /// <summary>(aHigh + aLow) / (bHigh + bLow) as q + quotientLow, accurate to about 2^-100 relative; the pair is not normalised.</summary>
    public static double Divide(double aHigh, double aLow, double bHigh, double bLow, out double quotientLow)
    {
        var q = aHigh / bHigh;
        var p = q * bHigh;
        var residual = (((aHigh - p) - MathBlockDoubleTranscendental.TwoProductError(q, bHigh, p)) + aLow) - q * bLow;
        quotientLow = residual / bHigh;
        return q;
    }

    /// <summary>The sum of the pairs (aHigh + aLow) + (bHigh + bLow), rounded once to a double.</summary>
    public static double Sum(double aHigh, double aLow, double bHigh, double bLow)
    {
        var sum = MathBlockDoubleTranscendental.TwoSum(aHigh, bHigh, out var error);
        return sum + ((error + aLow) + bLow);
    }
}
