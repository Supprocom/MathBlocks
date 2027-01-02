namespace Supprocom.MathBlocks;

// The double-precision hyperbolic functions as shared-core code, with the ranges and thresholds of fdlibm e_sinh.c, e_cosh.c and s_tanh.c (tiny values returned
// as they are, plus or minus one from 22, the exponential alone from 22). Plain static methods, no BCL Math calls, bit-identical on every route.
// fdlibm's own forms (h (2t - t^2/(t+1)), 0.5 t + 0.5/t, t/(t+2) over a one ulp expm1 or exp) measured up to 1.9 (sinh), 1.2 (cosh) and 2.4 (tanh) ulp, so
// below 22 the three are evaluated in double-double from e_exp.c's reduction and Remez form: expm1 as a pair (ExpMinusOneParts), then the same algebra
// (sinh = (m + m/(m+1))/2, cosh = (e + 1/e)/2, tanh = m/(m+2) with m = expm1(2x)) with one final rounding. From 22, sinh and cosh are half of G1's exp (with
// the e_exp.c core scaled by 2^1023 or 2^1024 between 709.78 and the overflow threshold, where exp itself overflows), tanh is one.
// Bounds: sinh 2 ulp, cosh and tanh 1 ulp (the CUDA Math API double functions); measured by MathBlockDoubleTrigPowAccuracyTests.
// NaN gives the canonical NaN (0x7ff8000000000000); the infinities and the overflow follow fdlibm (sinh(+-inf) = +-inf, cosh(+-inf) = +inf, tanh(+-inf) = +-1).
internal static class MathBlockDoubleHyperbolic
{
    // The high words of 22, the logarithm of the largest double and 2^-55: where fdlibm changes the formula of the hyperbolic
    // functions.
    private const int
        TwentyTwoHighWord = 0x40360000,
        LogarithmOfLargestHighWord = 0x40862E42,
        TwoToMinus55HighWord = 0x3c800000;

    // Half of ln 2, below which the exponential needs no reduction, and the argument from which the reduction takes k = 1025.
    private const double
        HalfLn2 = 0.34657359027997264,
        SecondReductionArgument = 710.13;

    // The two powers of two that the reduction of an overflowing exponential takes.
    private const int
        LowerReductionExponent = 1024,
        UpperReductionExponent = 1025;

    // The high and low words of the sinh and cosh overflow threshold of double (710.4758600739439 = 0x408633ce8fb9f87d); the argument above it has no finite result.
    private const int OverflowHigh = 0x408633ce;
    private const uint OverflowLow = 0x8fb9f87d;

    // True for |x| in [log(maxdouble), overflow threshold]: the high word is below 0x408633ce, or equal with a low word at most 0x8fb9f87d.
    private static bool BelowOverflow(int ix, double x)
    {
        if (ix < OverflowHigh)
        {
            MathBlockTrace.RecordBranch(166);
            return true;
        }

        if (ix == OverflowHigh && MathBlockDoubleWords.Low(x) <= OverflowLow)
        {
            MathBlockTrace.RecordBranch(166);
            return true;
        }

        return false;
    }

    // exp(x) / 2 for x in [log(maxdouble), overflow threshold], where exp(x) itself overflows: the e_exp.c core on x - k ln 2 (k = 1024 or 1025, the
    // products k * ln2_hi exact), scaled by 2^(k - 1). One rounding, so the result is within the exp error, where fdlibm's exp(x/2)^2 is not (about 1.6 ulp).
    private static double HalfExponential(double x)
    {
        var k = LowerReductionExponent;
        if (x > SecondReductionArgument)
        {
            MathBlockTrace.RecordBranch(167);
            k = UpperReductionExponent;
        }

        var hi = x - k * MathBlockDoubleTranscendental.Ln2High;
        var lo = k * MathBlockDoubleTranscendental.Ln2Low;
        return MathBlockBits64.ScaleB(MathBlockDoubleTranscendental.ExpReduced(hi, lo), k - 1);
    }

    // exp(x) - 1 as a double-double (hi + low) for 0 < x <= 45: e_exp.c's reduction x = k ln 2 + (hi - lo) and its c / (2 - c) correction, the pieces added in double-double.
    private static double ExpMinusOneParts(double x, out double low)
    {
        double count;
        if (x <= HalfLn2)
        {
            MathBlockTrace.RecordBranch(168);
            count = 0.0;
        }
        else
        {
            count = MathBlockBits64.Floor(MathBlockDoubleTranscendental.InverseLn2 * x + 0.5);
        }
        var hi = x - count * MathBlockDoubleTranscendental.Ln2High;
        var lo = count * MathBlockDoubleTranscendental.Ln2Low;
        var r = hi - lo;
        var tail = (hi - r) - lo;
        var t = r * r;
        var c = r - t * (MathBlockDoubleTranscendental.ExpP1 + t * (MathBlockDoubleTranscendental.ExpP2 + t * (MathBlockDoubleTranscendental.ExpP3 + t * (MathBlockDoubleTranscendental.ExpP4 + t * MathBlockDoubleTranscendental.ExpP5))));
        var u = (r * c) / (2.0 - c);
        var mHigh = MathBlockDoubleTranscendental.TwoSum(r, u, out var mError);
        var mLow = mError + tail;
        if (count == 0.0)
        {
            low = mLow;
            return mHigh;
        }

        // exp(x) = 2^k (1 + m), so exp(x) - 1 = 2^k + 2^k m - 1.
        var eHigh = MathBlockDoubleTranscendental.TwoSum(1.0, mHigh, out var eError);
        var eLow = eError + mLow;
        var scale = (int)count;
        var scaledHigh = MathBlockBits64.ScaleB(eHigh, scale);
        var scaledLow = MathBlockBits64.ScaleB(eLow, scale);
        var high = MathBlockDoubleTranscendental.TwoSum(scaledHigh, -1.0, out var error);
        low = error + scaledLow;
        return high;
    }

    // sinh(x) for 2^-28 <= x < 22: (m + m / (m + 1)) / 2 with m = expm1(x).
    private static double SineBelow22(double x)
    {
        var m = ExpMinusOneParts(x, out var mLow);
        var denominator = MathBlockDoubleTranscendental.TwoSum(m, 1.0, out var denominatorError);
        var q = MathBlockDoubleParts.Divide(m, mLow, denominator, denominatorError + mLow, out var qLow);
        return 0.5 * MathBlockDoubleParts.Sum(m, mLow, q, qLow);
    }

    // cosh(x) for 2^-55 <= x < 22: (e + 1 / e) / 2 with e = exp(x) = 1 + expm1(x).
    private static double CosineBelow22(double x)
    {
        var m = ExpMinusOneParts(x, out var mLow);
        var e = MathBlockDoubleTranscendental.TwoSum(1.0, m, out var eError);
        var eLow = eError + mLow;
        var inverse = MathBlockDoubleParts.Divide(1.0, 0.0, e, eLow, out var inverseLow);
        return 0.5 * MathBlockDoubleParts.Sum(e, eLow, inverse, inverseLow);
    }

    /// <summary>sinh(value) (fdlibm e_sinh.c): odd, exact for tiny values, infinite beyond the overflow threshold.</summary>
    public static double HyperbolicSine(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        var jx = MathBlockDoubleWords.High(value);
        var ix = jx & MathBlockDoubleHighWords.Magnitude;
        if (ix >= MathBlockDoubleHighWords.Infinity)
        {
            MathBlockTrace.RecordBranch(169);
            return value;
        }

        if (ix < TwentyTwoHighWord)
        {
            MathBlockTrace.RecordBranch(170);
            if (ix < MathBlockDoubleHighWords.TwoToMinus28)
            {
                MathBlockTrace.RecordBranch(170);
                return value;
            }

            var below = SineBelow22(MathBlockBits64.Abs(value));
            return jx < 0 ? -below : below;
        }

        if (ix < LogarithmOfLargestHighWord)
        {
            MathBlockTrace.RecordBranch(171);
            var big = 0.5 * MathBlockDoubleTranscendental.Exponential(MathBlockBits64.Abs(value));
            return jx < 0 ? -big : big;
        }

        if (BelowOverflow(ix, value))
        {
            var half = HalfExponential(MathBlockBits64.Abs(value));
            return jx < 0 ? -half : half;
        }

        return jx < 0 ? -MathBlockDoubleWords.PositiveInfinity() : MathBlockDoubleWords.PositiveInfinity();
    }

    /// <summary>cosh(value) (fdlibm e_cosh.c): even, infinite beyond the overflow threshold.</summary>
    public static double HyperbolicCosine(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        var ix = MathBlockDoubleWords.High(value) & MathBlockDoubleHighWords.Magnitude;
        if (ix >= MathBlockDoubleHighWords.Infinity)
        {
            MathBlockTrace.RecordBranch(169);
            return MathBlockDoubleWords.PositiveInfinity();
        }

        if (ix < TwoToMinus55HighWord)
        {
            MathBlockTrace.RecordBranch(172);
            return 1.0;
        }

        if (ix < TwentyTwoHighWord)
        {
            MathBlockTrace.RecordBranch(172);
            return CosineBelow22(MathBlockBits64.Abs(value));
        }

        if (ix < LogarithmOfLargestHighWord)
        {
            MathBlockTrace.RecordBranch(171);
            return 0.5 * MathBlockDoubleTranscendental.Exponential(MathBlockBits64.Abs(value));
        }

        if (BelowOverflow(ix, value))
            return HalfExponential(MathBlockBits64.Abs(value));
        return MathBlockDoubleWords.PositiveInfinity();
    }

    /// <summary>tanh(value) (fdlibm s_tanh.c thresholds): odd, plus or minus one from 22, the value itself below 2^-55; t / (t + 2) with t = expm1(2|x|), divided in double-double so the sum t + 2 does not cost a rounding.</summary>
    public static double HyperbolicTangent(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        var jx = MathBlockDoubleWords.High(value);
        var ix = jx & MathBlockDoubleHighWords.Magnitude;
        if (ix >= MathBlockDoubleHighWords.Infinity)
        {
            MathBlockTrace.RecordBranch(169);
            return jx >= 0 ? 1.0 : -1.0;
        }

        double z;
        if (ix < TwentyTwoHighWord)
        {
            MathBlockTrace.RecordBranch(173);
            if (ix < TwoToMinus55HighWord)
            {
                MathBlockTrace.RecordBranch(173);
                return value;
            }
            // m / (m + 2) with m = expm1(2|x|) in double-double.
            var m = ExpMinusOneParts(2.0 * MathBlockBits64.Abs(value), out var mLow);
            var denominator = MathBlockDoubleTranscendental.TwoSum(m, 2.0, out var denominatorError);
            var q = MathBlockDoubleParts.Divide(m, mLow, denominator, denominatorError + mLow, out var qLow);
            z = q + qLow;
        }
        else
        {
            z = 1.0;
        }

        return jx >= 0 ? z : -z;
    }
}
