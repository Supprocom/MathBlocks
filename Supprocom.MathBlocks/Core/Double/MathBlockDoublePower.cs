// MA0051: pow is the fdlibm algorithm with its exact special-case ladder, written as one flow so the transpiled code keeps its shape.
#pragma warning disable MA0051

namespace Supprocom.MathBlocks;

// The double-precision cube root and power as shared-core code: cbrt is fdlibm s_cbrt.c (a 5 bit polynomial start, a 23 bit rational step, a chopped
// Newton step; error below 0.667 ulp, bound 1 ulp) and pow is fdlibm e_pow.c (log2 of x as t1 + t2 to 70 bits by the L1..L6 series, y times it as a
// hi/lo product, then 2^(p_h + p_l) by the P1..P5 series; bound 2 ulp), the CUDA Math API double bounds. pow carries its own log and exp parts as fdlibm does.
// Plain static methods over doubles, no BCL Math calls, bit-identical on every route. NaN gives the canonical NaN (0x7ff8000000000000), also for a negative
// base with a non-integer exponent; the special values follow fdlibm (pow(x, +-0) = 1 even for NaN x, pow(1, NaN) = NaN as e_pow.c, the infinities and the signed zeros as e_pow.c).
// Measured against a 384-bit reference by MathBlockDoubleTrigPowAccuracyTests.
internal static class MathBlockDoublePower
{
    // The high words and the mantissa splits at which fdlibm e_pow.c changes its formula: 2^31, 2^64, just below 1, 1024, 1075
    // and the square roots of 3/2 and 3.
    private const int
        HugeExponent = 0x41e00000,
        OverflowingExponent = 0x43f00000,
        BelowOne = 0x3fefffff,
        OverflowProduct = 0x40900000,
        UnderflowProduct = 0x4090cc00,
        SquareRootThreeHalvesFraction = 0x3988E,
        SquareRootThreeFraction = 0xBB67A;

    // The high word holds the top 20 bits of the significand, so for an exponent of y above 20 the units bit of y is in the low word; 1 is the
    // code of an odd integer exponent.
    private const int
        MantissaHighBits = 20,
        OddInteger = 1;

    // s_cbrt.c
    private const int CbrtB1 = 715094163;
    private const int CbrtB2 = 696219795;
    private const double CbrtC = 5.42857142857142815906e-01;
    private const double CbrtD = -7.05306122448979611050e-01;
    private const double CbrtE = 1.41428571428571436819e+00;
    private const double CbrtF = 1.60714285714285720630e+00;
    private const double CbrtG = 3.57142857142857150787e-01;

    // Constants of fdlibm e_pow.c.
    private const double
        PowDpH1 = 5.84962487220764160156e-01,
        PowDpL1 = 1.35003920212974897128e-08,
        PowTwo53 = 9007199254740992.0,
        PowL1 = 5.99999999999994648725e-01,
        PowL2 = 4.28571428578550184252e-01,
        PowL3 = 3.33333329818377432918e-01,
        PowL4 = 2.72728123808534006489e-01,
        PowL5 = 2.30660745775561754067e-01,
        PowL6 = 2.06975017800338417784e-01,
        PowLg2 = 6.93147180559945286227e-01,
        PowLg2High = 6.93147182464599609375e-01,
        PowLg2Low = -1.90465429995776804525e-09,
        PowOvt = 8.0085662595372944372e-17,
        PowCp = 9.61796693925975554329e-01,
        PowCpHigh = 9.61796700954437255859e-01,
        PowCpLow = -7.02846165095275826516e-09,
        PowInvLn2High = 1.44269502162933349609e+00,
        PowInvLn2Low = 1.92596299112661746887e-08;

    /// <summary>cbrt(value) (fdlibm s_cbrt.c), odd, exact for zero, infinities and cubes it rounds to; the canonical NaN for NaN.</summary>
    public static double CubeRoot(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        var hx = MathBlockDoubleWords.High(value);
        var sign = MathBlockBits64.ToBits(value) & MathBlockBits64.SignMask;
        hx &= 0x7fffffff;
        if (hx >= MathBlockDoubleHighWords.Infinity)
        {
            MathBlockTrace.RecordBranch(359);
            return value;
        }

        if ((hx | (int)MathBlockDoubleWords.Low(value)) == 0)
            return value;
        var x = MathBlockDoubleWords.WithHigh(value, hx);
        double t;
        if (hx < MathBlockDoubleHighWords.SmallestNormal)
        {
            MathBlockTrace.RecordBranch(359);
            t = MathBlockDoubleWords.FromWords(0x43500000, 0u);
            t *= x;
            t = MathBlockDoubleWords.WithHigh(t, MathBlockDoubleWords.High(t) / 3 + CbrtB2);
        }
        else
        {
            t = MathBlockDoubleWords.FromWords(hx / 3 + CbrtB1, 0u);
        }

        var r = t * t / x;
        var s = CbrtC + r * t;
        t *= CbrtG + CbrtF / (s + CbrtE + CbrtD / s);
        t = MathBlockDoubleWords.WithHigh(MathBlockDoubleWords.ClearLow(t), MathBlockDoubleWords.High(t) + 1);
        s = t * t;
        r = x / s;
        var w = t + t;
        r = (r - t) / (w + r);
        t += t * r;
        return MathBlockBits64.FromBits(MathBlockBits64.ToBits(t) | sign);
    }

    // 0 if y is not an integer, 1 if y is an odd integer, 2 if it is even (e_pow.c yisint, for a negative x).
    private static int IntegerKind(int iy, uint ly)
    {
        if (iy >= MathBlockDoubleHighWords.TwoTo53)
        {
            MathBlockTrace.RecordBranch(360);
            return 2;
        }

        if (iy < MathBlockDoubleHighWords.One)
        {
            MathBlockTrace.RecordBranch(360);
            return 0;
        }

        var k = (iy >> 20) - 0x3ff;
        if (k > MantissaHighBits)
        {
            MathBlockTrace.RecordBranch(360);
            var j = ly >> (52 - k);
            if ((j << (52 - k)) == ly)
                return 2 - (int)(j & 1u);
        }
        else if (ly == 0u)
        {
            var j = iy >> (20 - k);
            if ((j << (20 - k)) == iy)
                return 2 - (j & 1);
        }

        return 0;
    }

    // e_pow.c, |y| above 2^31 and x within 2^-20 of 1: log2(ax) as t1 + t2 from the series x - x^2/2 + x^3/3 - x^4/4.
    private static void LogNearOne(double ax, out double t1, out double t2)
    {
        var t = ax - 1.0;
        var w = (t * t) * (0.5 - t * (0.3333333333333333333333 - t * 0.25));
        // The one change to e_pow.c: ivln2_h has 24 bits, so ivln2_h * t is exact only for t of at most 29 bits, and t has up to 32; t is split at its high word (21 bits) and the low part joins v.
        var th = MathBlockDoubleWords.ClearLow(t);
        var u = PowInvLn2High * th;
        var v = (t - th) * PowInvLn2High + t * PowInvLn2Low - w * MathBlockDoubleTranscendental.InverseLn2;
        t1 = MathBlockDoubleWords.ClearLow(u + v);
        t2 = v - (t1 - u);
    }

    // e_pow.c: log2(ax) = t1 + t2 for the normal case, from ss = (x - 1)/(x + 1) or (x - 1.5)/(x + 1.5) and the L1..L6 series.
    private static void LogTwoParts(double ax, int ix, out double t1, out double t2)
    {
        var n = 0;
        if (ix < MathBlockDoubleHighWords.SmallestNormal)
        {
            MathBlockTrace.RecordBranch(361);
            ax *= PowTwo53;
            n -= 53;
            ix = MathBlockDoubleWords.High(ax);
        }

        n += (ix >> 20) - 0x3ff;
        // The 20-bit fraction mask of an IEEE binary64 high word (fdlibm e_pow.c).
        var j = ix & 0x000fffff;
        ix = j | 0x3ff00000;
        int k;
        if (j <= SquareRootThreeHalvesFraction)
        {
            MathBlockTrace.RecordBranch(361);
            k = 0;
        }
        else if (j < SquareRootThreeFraction)
        {
            MathBlockTrace.RecordBranch(361);
            k = 1;
        }
        else
        {
            k = 0;
            n += 1;
            ix -= 0x00100000;
        }

        ax = MathBlockDoubleWords.WithHigh(ax, ix);
        var bp = k == 0 ? 1.0 : 1.5;
        var u = ax - bp;
        var v = 1.0 / (ax + bp);
        var ss = u * v;
        var sh = MathBlockDoubleWords.ClearLow(ss);
        var th = MathBlockDoubleWords.FromWords(((ix >> 1) | 0x20000000) + 0x00080000 + (k << 18), 0u);
        var tl = ax - (th - bp);
        var sl = v * ((u - sh * th) - sh * tl);
        var s2 = ss * ss;
        var r = s2 * s2 * (PowL1 + s2 * (PowL2 + s2 * (PowL3 + s2 * (PowL4 + s2 * (PowL5 + s2 * PowL6)))));
        r += sl * (sh + ss);
        s2 = sh * sh;
        th = MathBlockDoubleWords.ClearLow(3.0 + s2 + r);
        tl = r - ((th - 3.0) - s2);
        u = sh * th;
        v = sl * th + tl * ss;
        var ph = MathBlockDoubleWords.ClearLow(u + v);
        var pl = v - (ph - u);
        var zh = PowCpHigh * ph;
        var zl = PowCpLow * ph + pl * PowCp + (k == 0 ? 0.0 : PowDpL1);
        var t = (double)n;
        var dh = k == 0 ? 0.0 : PowDpH1;
        t1 = MathBlockDoubleWords.ClearLow(((zh + zl) + dh) + t);
        t2 = zl - (((t1 - t) - dh) - zh);
    }

    // e_pow.c: s * 2^(y * (t1 + t2)) for the split log2; infinite or zero (with the sign s) beyond the double range.
    private static double ExponentialParts(double y, double t1, double t2, double s)
    {
        var y1 = MathBlockDoubleWords.ClearLow(y);
        var pl = (y - y1) * t1 + y * t2;
        var ph = y1 * t1;
        var z = pl + ph;
        var j = MathBlockDoubleWords.High(z);
        var i = MathBlockDoubleWords.Low(z);
        if (j >= OverflowProduct)
        {
            MathBlockTrace.RecordBranch(362);
            if (((uint)(j - 0x40900000) | i) != 0u)
                return s * MathBlockDoubleWords.PositiveInfinity();
            if (pl + PowOvt > z - ph)
            {
                MathBlockTrace.RecordBranch(362);
                return s * MathBlockDoubleWords.PositiveInfinity();
            }
        }
        else if ((j & MathBlockDoubleHighWords.Magnitude) >= UnderflowProduct)
        {
            MathBlockTrace.RecordBranch(362);
            if (((uint)j - 0xc090cc00u | i) != 0u)
                return s * 0.0;
            if (pl <= z - ph)
                return s * 0.0;
        }

        var absolute = j & MathBlockDoubleHighWords.Magnitude;
        var k = (absolute >> 20) - 0x3ff;
        var n = 0;
        if (absolute > MathBlockDoubleHighWords.Half)
        {
            MathBlockTrace.RecordBranch(363);
            n = j + (0x00100000 >> (k + 1));
            k = ((n & MathBlockDoubleHighWords.Magnitude) >> 20) - 0x3ff;
            var tt = MathBlockDoubleWords.FromWords(n & ~(0x000fffff >> k), 0u);
            // The 20-bit fraction mask of an IEEE binary64 high word (fdlibm e_pow.c).
            n = ((n & 0x000fffff) | 0x00100000) >> (20 - k);
            if (j < 0)
                n = -n;
            ph -= tt;
        }

        var t = MathBlockDoubleWords.ClearLow(pl + ph);
        var u = t * PowLg2High;
        var v = (pl - (t - ph)) * PowLg2 + t * PowLg2Low;
        z = u + v;
        var w = v - (z - u);
        t = z * z;
        var t1b = z - t * (MathBlockDoubleTranscendental.ExpP1 + t * (MathBlockDoubleTranscendental.ExpP2 + t * (MathBlockDoubleTranscendental.ExpP3 + t * (MathBlockDoubleTranscendental.ExpP4 + t * MathBlockDoubleTranscendental.ExpP5))));
        var r = (z * t1b) / (t1b - 2.0) - (w + z * w);
        z = 1.0 - (r - z);
        j = MathBlockDoubleWords.High(z);
        j += n << 20;
        if ((j >> 20) <= 0)
            z = MathBlockBits64.ScaleB(z, n);
        else
            z = MathBlockDoubleWords.WithHigh(z, MathBlockDoubleWords.High(z) + (n << 20));
        return s * z;
    }

    // e_pow.c: x^y for |y| > 2^31: immediate overflow/underflow outside the neighbourhood of 1, or LogNearOne + ExponentialParts.
    private static double PowerHugeExponent(double ax, int ix, double y, int hy, int iy, double s)
    {
        if (iy > OverflowingExponent)
        {
            MathBlockTrace.RecordBranch(365);
            if (ix <= BelowOne)
            {
                MathBlockTrace.RecordBranch(365);
                return hy < 0 ? MathBlockDoubleWords.PositiveInfinity() : 0.0;
            }

            return hy > 0 ? MathBlockDoubleWords.PositiveInfinity() : 0.0;
        }

        if (ix < BelowOne)
        {
            MathBlockTrace.RecordBranch(365);
            return hy < 0 ? s * MathBlockDoubleWords.PositiveInfinity() : s * 0.0;
        }

        if (ix > MathBlockDoubleHighWords.One)
        {
            MathBlockTrace.RecordBranch(365);
            return hy > 0 ? s * MathBlockDoubleWords.PositiveInfinity() : s * 0.0;
        }

        LogNearOne(ax, out var t1, out var t2);
        return ExponentialParts(y, t1, t2, s);
    }

    /// <summary>x raised to y (fdlibm e_pow.c): the canonical NaN for a negative base with a non-integer exponent and for NaN; infinite or zero beyond the double range.</summary>
    public static double Power(double x, double y)
    {
        var hx = MathBlockDoubleWords.High(x);
        var lx = MathBlockDoubleWords.Low(x);
        var hy = MathBlockDoubleWords.High(y);
        var ly = MathBlockDoubleWords.Low(y);
        var ix = hx & MathBlockDoubleHighWords.Magnitude;
        var iy = hy & MathBlockDoubleHighWords.Magnitude;
        if ((iy | (int)ly) == 0)
            return 1.0;
        if (MathBlockBits64.IsNaN(x) || MathBlockBits64.IsNaN(y))
            return MathBlockDoubleWords.QuietNaN();
        var yisint = hx < 0 ? IntegerKind(iy, ly) : 0;
        if (ly == 0u)
        {
            if (iy == MathBlockDoubleHighWords.Infinity)
            {
                MathBlockTrace.RecordBranch(364);
                if (((ix - 0x3ff00000) | (int)lx) == 0)
                    return MathBlockDoubleWords.QuietNaN();
                if (ix >= MathBlockDoubleHighWords.One)
                {
                    MathBlockTrace.RecordBranch(364);
                    return hy >= 0 ? y : 0.0;
                }

                return hy < 0 ? -y : 0.0;
            }

            if (iy == MathBlockDoubleHighWords.One)
            {
                MathBlockTrace.RecordBranch(364);
                return hy < 0 ? 1.0 / x : x;
            }

            if (hy == MathBlockDoubleHighWords.Two)
            {
                MathBlockTrace.RecordBranch(364);
                return x * x;
            }

            if (hy == MathBlockDoubleHighWords.Half && hx >= 0)
            {
                MathBlockTrace.RecordBranch(364);
                return MathBlockDoubleWords.SquareRoot(x);
            }
        }

        var ax = MathBlockBits64.Abs(x);
        if (lx == 0u && (ix == MathBlockDoubleHighWords.Infinity || ix == 0 || ix == MathBlockDoubleHighWords.One))
        {
            MathBlockTrace.RecordBranch(364);
            var z = ax;
            if (hy < 0)
                z = 1.0 / z;
            if (hx < 0)
            {
                if (((ix - 0x3ff00000) | yisint) == 0)
                    return MathBlockDoubleWords.QuietNaN();
                if (yisint == OddInteger)
                {
                    MathBlockTrace.RecordBranch(364);
                    z = -z;
                }
            }

            return z;
        }

        var n = (hx >> 31) + 1;
        if ((n | yisint) == 0)
            return MathBlockDoubleWords.QuietNaN();
        var s = 1.0;
        if ((n | (yisint - 1)) == 0)
            s = -1.0;
        if (iy > HugeExponent)
        {
            MathBlockTrace.RecordBranch(365);
            return PowerHugeExponent(ax, ix, y, hy, iy, s);
        }

        LogTwoParts(ax, ix, out var t1, out var t2);
        return ExponentialParts(y, t1, t2, s);
    }
}
