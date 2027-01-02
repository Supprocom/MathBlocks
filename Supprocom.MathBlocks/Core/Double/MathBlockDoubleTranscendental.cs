namespace Supprocom.MathBlocks;

// The double-precision exponential and logarithm family as shared-core code: plain static methods over doubles, with no
// allocation, no collections, no generics and no BCL Math calls, so one source serves CoreCLR, the native device route and the soft route.
// Results are bit-identical on every route because only add, subtract, multiply, divide, compares and the bit-level helpers of
// MathBlockBits64 are used (all correctly rounded, no fused multiply-add). Accuracy is measured, not proven correctly rounded: the
// bound for all seven is 1 ulp, the published bound of the CUDA Math API double functions; MathBlockDoubleExpLogAccuracyTests measures it.
//
// Origin: exp, expm1 and log1p are the fdlibm algorithms (e_exp.c, s_expm1.c, s_log1p.c: Remez rational, hi/lo split of ln 2, correction c for the
// rounding of 1 + x), each below 1 ulp; the 0.6.1 Cephes versions measured up to 3.9 ulp (expm1) and were replaced. The scaling by 2^k is one
// ScaleB (one rounding) where fdlibm adds to the exponent word. log, log2 and log10 keep the 0.6.1 Cephes logarithm of the reduced mantissa, but add the
// exponent and mantissa parts in double-double (Dekker products, Knuth two-sum), so they round once and log2 of a power of two is exact. exp2 is new
// (0.6.1 had none): the fraction times ln 2 as a double-double feeds the e_exp.c core as hi - lo.
// The 0.8.0 changes to the single code of these operations are the single thresholds and the single bit layout only:
// the overflow and underflow limits of exp, which here are the double ones, and the explicit canonical NaN, which this class
// returns for every NaN input and every out-of-domain input (0x7ff8000000000000, the double form of the single canonical NaN 0x7fc00000).
// Cost does not depend on the value: the only branches are the special cases and the fixed argument classes of the reduction.
internal static class MathBlockDoubleTranscendental
{
    // The arguments at which the ported exponential and logarithm kernels overflow, underflow or change their formula.
    private const double
        HalfLn2 = 0.34657359027997264d,
        ExponentialOverflow = 709.782712893383973096d,
        ExponentialUnderflow = -745.13321910194110842d,
        BinaryExponentialOverflow = 1024d,
        BinaryExponentialUnderflow = -1075d,
        ExponentialMinusOneFloor = -38.816242111356935d,
        TwoToMinus54 = 5.5511151231257827e-17d,
        ExpMinusOneSplit = -0.25d,
        SquareRootHalf = 0.70710678118654752440d,
        LogOnePlusDomainEnd = -1d,
        TwoToMinus29 = 1.862645149230957e-09d,
        SquareRootTwoMinusOne = 0.41421356237309503d,
        SquareRootHalfMinusOne = -0.29289321881345254d,
        TwoTo53 = 9007199254740992d,
        SquareRootTwo = 1.4142135623730951d,
        TwoToMinus20 = 9.5367431640625e-07d;

    // The exponents k at which fdlibm s_expm1.c changes how it adds the one back.
    private const int
        HalvedExponent = -1,
        DoubledExponent = 1,
        NegativeExponent = -2,
        LargeExponent = 56,
        MantissaHighBits = 20;

    // The Remez coefficients of fdlibm e_exp.c, shared by every double function that reduces by ln 2, with the hi/lo split of ln 2 and 1/ln 2.
    internal const double
        ExpP1 = 1.66666666666666019037e-01,
        ExpP2 = -2.77777777770155933842e-03,
        ExpP3 = 6.61375632143793436117e-05,
        ExpP4 = -1.65339022054652515390e-06,
        ExpP5 = 4.13813679705723846039e-08,
        Ln2High = 6.93147180369123816490e-01,
        Ln2Low = 1.90821492927058770002e-10,
        InverseLn2 = 1.44269504088896338700;

    // The high part of Dekker's split of a: 26 significant bits, so a product of two high parts is exact.
    internal static double SplitHigh(double a)
    {
        var scaled = 134217729d * a;
        return scaled - (scaled - a);
    }

    // The exact rounding error of the product p = a * b (Dekker, no fused multiply-add): a * b = p + error.
    internal static double TwoProductError(double a, double b, double p)
    {
        var aHigh = SplitHigh(a);
        var aLow = a - aHigh;
        var bHigh = SplitHigh(b);
        var bLow = b - bHigh;
        return (((aHigh * bHigh - p) + aHigh * bLow) + aLow * bHigh) + aLow * bLow;
    }

    // Knuth's two-sum: the sum s = a + b and its exact rounding error, a + b = s + error, for any a and b.
    internal static double TwoSum(double a, double b, out double error)
    {
        var sum = a + b;
        var virtualB = sum - a;
        error = (a - (sum - virtualB)) + (b - virtualB);
        return sum;
    }

    // fdlibm e_exp.c: exp(hi - lo) for a reduced argument held as hi - lo, |hi - lo| <= 0.5 ln 2 (+ rounding), by the Remez form
    // exp(x) = 1 - ((lo - x c / (2 - c)) - hi) with c = x - x^2 (P1 + x^2 (P2 + ... P5)) and x = hi - lo; below one ulp.
    internal static double ExpReduced(double hi, double lo)
    {
        var x = hi - lo;
        var t = x * x;
        var c = x - t * (ExpP1 + t * (ExpP2 + t * (ExpP3
            + t * (ExpP4 + t * ExpP5))));
        return 1d - ((lo - (x * c) / (2d - c)) - hi);
    }

    // The nearest integer to value / ln 2 with halves away from zero (fdlibm: (int)(invln2 * x +- 0.5)); zero inside 0.5 ln 2.
    private static double RoundByLogTwo(double value)
    {
        if (MathBlockBits64.Abs(value) <= HalfLn2)
        {
            MathBlockTrace.RecordBranch(174);
            return 0d;
        }

        var scaled = InverseLn2 * value;
        return value >= 0d ? MathBlockBits64.Floor(scaled + 0.5d) : MathBlockBits64.Ceiling(scaled - 0.5d);
    }

    /// <summary>exp(value) (fdlibm e_exp.c): infinite above ln(max), zero below ln(min subnormal / 2), the canonical NaN for NaN.</summary>
    public static double Exponential(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        if (value > ExponentialOverflow)
        {
            MathBlockTrace.RecordBranch(175);
            return MathBlockDoubleWords.PositiveInfinity();
        }

        if (value < ExponentialUnderflow)
        {
            MathBlockTrace.RecordBranch(350);
            return 0d;
        }

        var count = RoundByLogTwo(value);
        var hi = value - count * Ln2High;
        var lo = count * Ln2Low;
        return MathBlockBits64.ScaleB(ExpReduced(hi, lo), (int)count);
    }

    /// <summary>2^value: infinite from 1024, zero below -1075 (the tie at -1075 rounds to even, zero), the canonical NaN for NaN.</summary>
    public static double Exponential2(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        if (value >= BinaryExponentialOverflow)
        {
            MathBlockTrace.RecordBranch(351);
            return MathBlockDoubleWords.PositiveInfinity();
        }

        if (value < BinaryExponentialUnderflow)
        {
            MathBlockTrace.RecordBranch(352);
            return 0d;
        }

        // value = count + fraction exactly, |fraction| <= 0.5; fraction * ln 2 = hi + tail as a double-double, so the reduced argument is hi - lo with lo = -tail.
        var count = MathBlockBits64.Floor(value + 0.5d);
        var fraction = value - count;
        var hi = fraction * 0.69314718055994528622676398299518041312694549560546875d;
        var tail = TwoProductError(fraction, 0.69314718055994528622676398299518041312694549560546875d, hi)
                   + fraction * 0.0000000000000000231904681384629961548730545043945312500d;
        return MathBlockBits64.ScaleB(ExpReduced(hi, -tail), (int)count);
    }

    private static double ReconstructExponentialMinusOne(int k, double x, double e)
    {
        if (k == HalvedExponent)
        {
            MathBlockTrace.RecordBranch(354);
            return 0.5d * (x - e) - 0.5d;
        }

        if (k == DoubledExponent)
        {
            MathBlockTrace.RecordBranch(354);
            if (x < ExpMinusOneSplit)
            {
                MathBlockTrace.RecordBranch(354);
                return -2d * (e - (x + 0.5d));
            }

            return 1d + 2d * (x - e);
        }

        if (k <= NegativeExponent || k > LargeExponent)
        {
            MathBlockTrace.RecordBranch(354);
            return MathBlockBits64.ScaleB(1d - (e - x), k) - 1d;
        }

        if (k < MantissaHighBits)
        {
            MathBlockTrace.RecordBranch(354);
            var below = 1d - MathBlockBits64.ScaleB(1d, -k);
            return MathBlockBits64.ScaleB(below - (e - x), k);
        }

        var y = (x - (e + MathBlockBits64.ScaleB(1d, -k))) + 1d;
        return MathBlockBits64.ScaleB(y, k);
    }

    /// <summary>exp(value) - 1 (fdlibm s_expm1.c, with its k = +-1, small-argument and large-k paths); -1 below -56 ln 2, infinite above ln(max), the canonical NaN for NaN.</summary>
    public static double ExponentialMinusOne(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        if (value > ExponentialOverflow)
        {
            MathBlockTrace.RecordBranch(353);
            return MathBlockDoubleWords.PositiveInfinity();
        }

        if (value < ExponentialMinusOneFloor)
        {
            MathBlockTrace.RecordBranch(353);
            return -1d;
        }

        if (MathBlockBits64.Abs(value) < TwoToMinus54)
        {
            MathBlockTrace.RecordBranch(353);
            return value;
        }

        var count = RoundByLogTwo(value);
        var k = (int)count;
        var x = value;
        var c = 0d;
        if (k != 0)
        {
            var hi = value - count * Ln2High;
            var lo = count * Ln2Low;
            x = hi - lo;
            c = (hi - x) - lo;
        }

        var halfX = 0.5d * x;
        var halfSquare = x * halfX;
        var r1 = 1d + halfSquare * (-3.33333333333331316428e-02d + halfSquare * (1.58730158725481460165e-03d + halfSquare * (-7.93650757867487942473e-05d
            + halfSquare * (4.00821782732936239552e-06d + halfSquare * -2.01099218183624371326e-07d))));
        var t = 3d - r1 * halfX;
        var e = halfSquare * ((r1 - t) / (6d - x * t));
        if (k == 0)
            return x - (x * e - halfSquare);
        e = (x * (e - c) - c) - halfSquare;
        return ReconstructExponentialMinusOne(k, x, e);
    }

    // The mantissa decomposition of a positive finite nonzero value: value = 2^exponent * (1 + reduced) with reduced in [-0.293, 0.414], and
    // ln(1 + reduced) = reduced + tail where tail is the rational correction (reduced * square * N / D - square / 2).
    private static void LogReduce(double value, out double exponent, out double reduced, out double tail)
    {
        var exponentInt = MathBlockBits64.ILogB(value) + 1;
        var mantissa = MathBlockBits64.ScaleB(value, -exponentInt);
        if (mantissa < SquareRootHalf)
        {
            MathBlockTrace.RecordBranch(355);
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
            return MathBlockDoubleWords.QuietNaN();
        if (MathBlockBits64.IsZero(value))
            return MathBlockDoubleWords.NegativeInfinity();
        if (MathBlockBits64.IsInfinity(value))
            return MathBlockDoubleWords.PositiveInfinity();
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
            return MathBlockDoubleWords.QuietNaN();
        if (MathBlockBits64.IsZero(value))
            return MathBlockDoubleWords.NegativeInfinity();
        if (MathBlockBits64.IsInfinity(value))
            return MathBlockDoubleWords.PositiveInfinity();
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
            return MathBlockDoubleWords.QuietNaN();
        if (MathBlockBits64.IsZero(value))
            return MathBlockDoubleWords.NegativeInfinity();
        if (MathBlockBits64.IsInfinity(value))
            return MathBlockDoubleWords.PositiveInfinity();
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

    private static double ReduceLogOnePlus(double value, out int k, out double c)
    {
        // value = u - 1 with u = 1 + value; u = 2^k m with m in [sqrt(1/2), sqrt(2)), f = m - 1, c the lost low part of 1 + value over u.
        double u;
        if (value < TwoTo53)
        {
            MathBlockTrace.RecordBranch(357);
            u = 1d + value;
            k = MathBlockBits64.ILogB(u);
            c = k > 0 ? 1d - (u - value) : value - (u - 1d);
            c /= u;
        }
        else
        {
            u = value;
            k = MathBlockBits64.ILogB(u);
            c = 0d;
        }

        var m = MathBlockBits64.ScaleB(u, -k);
        if (m >= SquareRootTwo)
        {
            MathBlockTrace.RecordBranch(357);
            m *= 0.5d;
            k++;
        }

        return m - 1d;
    }

    /// <summary>ln(1 + value) (fdlibm s_log1p.c, with its correction c for the rounding of 1 + value); minus infinity at -1, the canonical NaN below -1 and for NaN.</summary>
    public static double LogOnePlus(double value)
    {
        if (MathBlockBits64.IsNaN(value) || value < LogOnePlusDomainEnd)
        {
            MathBlockTrace.RecordBranch(356);
            return MathBlockDoubleWords.QuietNaN();
        }

        if (value == LogOnePlusDomainEnd)
        {
            MathBlockTrace.RecordBranch(356);
            return MathBlockDoubleWords.NegativeInfinity();
        }

        if (MathBlockBits64.IsInfinity(value))
            return MathBlockDoubleWords.PositiveInfinity();
        var magnitude = MathBlockBits64.Abs(value);
        if (magnitude < TwoToMinus29)
        {
            MathBlockTrace.RecordBranch(356);
            if (magnitude < TwoToMinus54)
            {
                MathBlockTrace.RecordBranch(356);
                return value;
            }

            return value - value * value * 0.5d;
        }

        var k = 0;
        var f = value;
        var c = 0d;
        var reduced = false;
        if (value > SquareRootTwoMinusOne || value <= SquareRootHalfMinusOne)
        {
            MathBlockTrace.RecordBranch(357);
            reduced = true;
            f = ReduceLogOnePlus(value, out k, out c);
        }

        var halfSquare = 0.5d * f * f;
        if (reduced && MathBlockBits64.Abs(f) < TwoToMinus20)
        {
            MathBlockTrace.RecordBranch(358);
            if (f == 0d)
            {
                if (k == 0)
                    return 0d;
                c += k * Ln2Low;
                return k * Ln2High + c;
            }

            var tiny = halfSquare * (1d - 0.66666666666666666d * f);
            if (k == 0)
                return f - tiny;
            return k * Ln2High - ((tiny - (k * Ln2Low + c)) - f);
        }

        var s = f / (2d + f);
        var z = s * s;
        var poly = z * (6.666666666666735130e-01d + z * (3.999999999940941908e-01d + z * (2.857142874366239149e-01d + z * (2.222219843214978396e-01d
            + z * (1.818357216161805012e-01d + z * (1.531383769920937332e-01d + z * 1.479819860511658591e-01d))))));
        if (k == 0)
            return f - (halfSquare - s * (halfSquare + poly));
        return k * Ln2High - ((halfSquare - (s * (halfSquare + poly) + (k * Ln2Low + c))) - f);
    }
}
