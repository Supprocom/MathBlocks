namespace Supprocom.MathBlocks;

// The double-precision exponential and logarithm family as shared-core code: plain static methods over doubles, with no
// allocation, no collections, no generics and no System.Math, so one source serves CoreCLR, the native device route and the soft route.
// Results are bit-identical on every route because only add, subtract, multiply, divide, compares and the bit-level helpers of
// MathBlockBits64 are used (all correctly rounded, no fused multiply-add). Accuracy is measured, not proven correctly rounded: the
// bound for all seven is 1 ulp, the published bound of the CUDA Math API double functions; MathBlockDoubleExpLogAccuracyTests measures it.
//
// Origin: the algorithms of 0.6.1 (4fad6aa), the last release with double: the Cephes rational exp(r) = 1 + 2 P(r) / (Q(r) - P(r)) after
// reduction by ln 2, and the Cephes rational logarithm of the reduced mantissa. Changes against 0.6.1, all for the 1 ulp bound:
//   - the exponent reduction uses the fdlibm split of ln 2 (a high part with trailing zero bits, so n * high is exact for |n| < 2^11);
//   - the logarithms add the exponent part and the mantissa part in double-double (Dekker products, Knuth two-sum), so log, log2 and log10
//     round once instead of three times, and log2 of a power of two is exact;
//   - exp2 and expm1 are new here (0.6.1 had no such operations).
// The 0.8.0 changes to the single code of these operations are the single thresholds and the single bit layout only (git log 4fad6aa..HEAD on
// ScalarMathBlocks.cs): the overflow and underflow limits of exp, which here are the double ones, and the explicit canonical NaN, which this class
// returns for every NaN input and every out-of-domain input (0x7ff8000000000000, the double form of the single canonical NaN 0x7fc00000).
// Cost does not depend on the value: the only branches are the special cases and the fixed argument classes of the reduction.
internal static class MathBlockDoubleTranscendental
{
    private static double QuietNaN() => MathBlockBits64.FromBits(MathBlockBits64.CanonicalNaNBits);

    private static double PositiveInfinity() => MathBlockBits64.FromBits(MathBlockBits64.ExponentMask);

    private static double NegativeInfinity() => MathBlockBits64.FromBits(MathBlockBits64.SignMask | MathBlockBits64.ExponentMask);

    // The high part of Dekker's split of a: 26 significant bits, so a product of two high parts is exact.
    private static double SplitHigh(double a)
    {
        var scaled = 134217729d * a;
        return scaled - (scaled - a);
    }

    // The exact rounding error of the product p = a * b (Dekker, no fused multiply-add): a * b = p + error.
    private static double TwoProductError(double a, double b, double p)
    {
        var aHigh = SplitHigh(a);
        var aLow = a - aHigh;
        var bHigh = SplitHigh(b);
        var bLow = b - bHigh;
        return (((aHigh * bHigh - p) + aHigh * bLow) + aLow * bHigh) + aLow * bLow;
    }

    // Knuth's two-sum: the sum s = a + b and its exact rounding error, a + b = s + error, for any a and b.
    private static double TwoSum(double a, double b, out double error)
    {
        var sum = a + b;
        var virtualB = sum - a;
        error = (a - (sum - virtualB)) + (b - virtualB);
        return sum;
    }

    // exp(reduced) - 1 for |reduced| <= ln(2) / 2 as the Cephes rational 2 P / (Q - P), accurate to the last bit even for tiny reduced.
    private static double ExpMinusOneReduced(double reduced)
    {
        var square = reduced * reduced;
        var numerator = reduced * ((
            0.000126177193074810590878d * square + 0.03029944077074419613d) * square + 1d);
        var denominator = (((
            0.00000300198505138664455042d * square + 0.00252448340349684104192d) * square +
            0.227265548208155028766d) * square + 2d);
        return 2d * numerator / (denominator - numerator);
    }

    // value - n ln 2 with n = round(value / ln 2): n * 0.693147180369123816490 is exact (the constant has 32 trailing zero bits).
    private static double ReduceByLogTwo(double value, out double count)
    {
        count = MathBlockBits64.Floor(1.44269504088896340736d * value + 0.5d);
        return (value - count * 0.693147180369123816490d) - count * 0.000000000190821492927058770002d;
    }

    /// <summary>exp(value): infinite above ln(max), zero below ln(min subnormal / 2), the canonical NaN for NaN.</summary>
    public static double Exponential(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return QuietNaN();
        if (value > 709.782712893383973096d)
            return PositiveInfinity();
        if (value < -745.13321910194110842d)
            return 0d;
        var reduced = ReduceByLogTwo(value, out var count);
        var result = 1d + ExpMinusOneReduced(reduced);
        return MathBlockBits64.ScaleB(result, (int)count);
    }

    /// <summary>2^value: infinite from 1024, zero below -1075 (the tie at -1075 rounds to even, zero), the canonical NaN for NaN.</summary>
    public static double Exponential2(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return QuietNaN();
        if (value >= 1024d)
            return PositiveInfinity();
        if (value < -1075d)
            return 0d;
        var count = MathBlockBits64.Floor(value + 0.5d);
        var fraction = value - count;
        // reduced = fraction * ln 2 as a double and a correction: ln 2 = high + low.
        var reduced = fraction * 0.69314718055994528622676398299518041312694549560546875d;
        var tail = TwoProductError(fraction, 0.69314718055994528622676398299518041312694549560546875d, reduced)
                   + fraction * 0.0000000000000000231904681384629961548730545043945312500d;
        var result = 1d + ExpMinusOneReduced(reduced);
        result += result * tail;
        return MathBlockBits64.ScaleB(result, (int)count);
    }

    /// <summary>exp(value) - 1 without cancellation near zero; -1 below -38, infinite above ln(max), the canonical NaN for NaN.</summary>
    public static double ExponentialMinusOne(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return QuietNaN();
        if (value > 709.782712893383973096d)
            return PositiveInfinity();
        if (value < -38d)
            return -1d;
        var reduced = ReduceByLogTwo(value, out var count);
        var small = ExpMinusOneReduced(reduced);
        var n = (int)count;
        if (n == 0)
            return small;
        if (n > 0 && n < 54)
        {
            // (2^n - 1) + 2^n * small: both parts exact, one rounding.
            var power = MathBlockBits64.ScaleB(1d, n);
            return (power - 1d) + power * small;
        }
        return MathBlockBits64.ScaleB(1d + small, n) - 1d;
    }

    // The mantissa decomposition of a positive finite nonzero value: value = 2^exponent * (1 + reduced) with reduced in [-0.293, 0.414], and
    // ln(1 + reduced) = reduced + tail where tail is the rational correction (reduced * square * N / D - square / 2).
    private static void LogReduce(double value, out double exponent, out double reduced, out double tail)
    {
        var exponentInt = MathBlockBits64.ILogB(value) + 1;
        var mantissa = MathBlockBits64.ScaleB(value, -exponentInt);
        if (mantissa < 0.70710678118654752440d)
        {
            exponentInt--;
            mantissa = 2d * mantissa - 1d;
        }
        else
        {
            mantissa -= 1d;
        }

        var square = mantissa * mantissa;
        var numerator = (((((
            0.000101875663804580931796d * mantissa + 0.497494994976747001425d) * mantissa +
            4.70579119878881725854d) * mantissa + 14.4989225341610930846d) * mantissa +
            17.9368678507819816313d) * mantissa + 7.70838733755885391666d);
        var denominator = (((((
            mantissa + 11.2873587189167450590d) * mantissa + 45.2279145837532221105d) * mantissa +
            82.9875266912776603211d) * mantissa + 71.1544750618563894466d) * mantissa +
            23.1251620126765340583d);
        exponent = exponentInt;
        reduced = mantissa;
        tail = mantissa * (square * numerator / denominator) - 0.5d * square;
    }

    /// <summary>ln(value): minus infinity at zero, plus infinity at plus infinity, the canonical NaN for NaN and negatives.</summary>
    public static double NaturalLogarithm(double value)
    {
        if (MathBlockBits64.IsNaN(value) || MathBlockBits64.Sign(value) < 0)
            return QuietNaN();
        if (MathBlockBits64.IsZero(value))
            return NegativeInfinity();
        if (MathBlockBits64.IsInfinity(value))
            return PositiveInfinity();
        LogReduce(value, out var exponent, out var reduced, out var tail);
        // exponent * ln 2 + reduced + tail, with ln 2 = high + low.
        var product = exponent * 0.69314718055994528622676398299518041312694549560546875d;
        var productError = TwoProductError(exponent, 0.69314718055994528622676398299518041312694549560546875d, product);
        var sum = TwoSum(product, reduced, out var sumError);
        return sum + (((productError + sumError) + exponent * 0.0000000000000000231904681384629961548730545043945312500d) + tail);
    }

    /// <summary>log2(value): exact for a power of two; zero, infinity and NaN as for ln.</summary>
    public static double BinaryLogarithm(double value)
    {
        if (MathBlockBits64.IsNaN(value) || MathBlockBits64.Sign(value) < 0)
            return QuietNaN();
        if (MathBlockBits64.IsZero(value))
            return NegativeInfinity();
        if (MathBlockBits64.IsInfinity(value))
            return PositiveInfinity();
        LogReduce(value, out var exponent, out var reduced, out var tail);
        // exponent + (reduced + tail) * log2(e), with log2(e) = high + low.
        var product = reduced * 1.442695040888963387004650940070860087871551513671875d;
        var productError = TwoProductError(reduced, 1.442695040888963387004650940070860087871551513671875d, product);
        var sum = TwoSum(exponent, product, out var sumError);
        var small = ((productError + sumError) + reduced * 0.0000000000000000203552737409310320491284484863281250d)
                    + tail * 1.442695040888963387004650940070860087871551513671875d;
        return sum + small;
    }

    /// <summary>log10(value): zero, infinity and NaN as for ln.</summary>
    public static double CommonLogarithm(double value)
    {
        if (MathBlockBits64.IsNaN(value) || MathBlockBits64.Sign(value) < 0)
            return QuietNaN();
        if (MathBlockBits64.IsZero(value))
            return NegativeInfinity();
        if (MathBlockBits64.IsInfinity(value))
            return PositiveInfinity();
        LogReduce(value, out var exponent, out var reduced, out var tail);
        // exponent * log10(2) + (reduced + tail) * log10(e), each constant as high + low.
        var exponentPart = exponent * 0.30102999566398119801746702250966336578130722045898437500d;
        var exponentError = TwoProductError(exponent, 0.30102999566398119801746702250966336578130722045898437500d, exponentPart);
        var mantissaPart = reduced * 0.43429448190325181666793241674895398318767547607421875d;
        var mantissaError = TwoProductError(reduced, 0.43429448190325181666793241674895398318767547607421875d, mantissaPart);
        var sum = TwoSum(exponentPart, mantissaPart, out var sumError);
        var small = (((exponentError + mantissaError) + sumError)
                     + (exponent * -0.000000000000000002803728127785170339013307220458984375d
                        + reduced * 0.0000000000000000109831965021676510988123245239257812500d))
                    + tail * 0.43429448190325181666793241674895398318767547607421875d;
        return sum + small;
    }

    /// <summary>ln(1 + value) without cancellation near zero; minus infinity at -1, the canonical NaN below -1 and for NaN.</summary>
    public static double LogOnePlus(double value)
    {
        if (MathBlockBits64.IsNaN(value) || value < -1d)
            return QuietNaN();
        if (value == -1d)
            return NegativeInfinity();
        if (MathBlockBits64.IsInfinity(value))
            return PositiveInfinity();
        var sum = 1d + value;
        if (sum == 1d)
            return value;
        // The rounding error of 1 + value, (sum - 1) - value, corrects ln(sum): ln(1 + value) = ln(sum) - error / sum.
        return NaturalLogarithm(sum) - ((sum - 1d) - value) / sum;
    }
}
