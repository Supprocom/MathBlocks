// MA0051: the fdlibm kernels (the Payne-Hanek style reduction in particular) are straight-line numeric code written to transpile as it stands; splitting them only adds calls on the device.
#pragma warning disable MA0051

namespace Supprocom.MathBlocks;

// The double-precision circular functions as shared-core code: sin, cos, tan, asin, acos, atan and atan2, plain static methods over doubles with
// no BCL Math calls, so one source serves CoreCLR, the native device route and the soft route (bit-identical: add, subtract, multiply, divide, compares,
// the bit-level helpers of MathBlockBits64 and the exact soft-double square root only; no fused multiply-add).
//
// Origin, ported with their exact constants, hi/lo splits and special paths: sin, cos and tan are fdlibm s_sin.c, s_cos.c and s_tan.c with k_sin.c, k_cos.c,
// k_tan.c and e_rem_pio2.c (all three Cody-Waite stages) with k_rem_pio2.c (the full reduction with the 66 x 24 bit table of 2/pi, so every finite
// argument is reduced correctly); asin and acos are e_asin.c and e_acos.c, atan is s_atan.c, atan2 is e_atan2.c.
// Measured against a 384-bit reference by MathBlockDoubleTrigPowAccuracyTests; the bound is 2 ulp (the CUDA Math API double functions).
// Differences from the C sources, none of them changing a result: no inexact flag raising (the huge + x > 1 and tiny additions), the n < 32 shortcut of
// rem_pio2 (it needs the table of high words of n pi/2) is replaced by the check it skips (always run, same results), and pi + tiny is pi.
// 0.8.0 rule, the double analogue: sin, cos and tan are computed for |x| <= DoubleTrigDomainLimit and are the canonical NaN (0x7ff8000000000000) beyond it,
// for NaN and for the infinities; asin and acos give the canonical NaN outside [-1, 1]; every NaN input gives the canonical NaN.
internal static class MathBlockDoubleTrigonometric
{
    // UGG override: UGG7001
    // Why: the codes of the ported kernels: the quadrant n mod 4, the tangent form of the tangent kernel (iy = 1, where -1 asks
    // for the cotangent form), the shifts of the last digit, the half that is found from the fraction, and the signs of y and x in atan2.
    private const int
        QuadrantOne = 1,
        QuadrantTwo = 2,
        TangentForm = 1,
        OneBitShift = 1,
        TwoBitShift = 2,
        FromFraction = 2,
        NegativeYPositiveX = 1,
        PositiveYNegativeX = 2;

    // UGG override: UGG7001
    // Why: the high words at which the fdlibm sine, cosine, tangent and pi/2 reduction change their formula.
    private const int
        TwoToMinus27 = 0x3e400000,
        CosineSplit = 0x3FD33333,
        CosineQuarterCap = 0x3fe90000,
        TangentBigArgument = 0x3FE59428,
        PiOverFourHighWord = 0x3fe921fb,
        ThreePiOverFourHighWord = 0x4002d97c,
        PiOverTwoHighWord = 0x3ff921fb,
        MediumReductionEnd = 0x413921fb;

    // UGG override: UGG7001
    // Why: the high words of the range ends of the fdlibm arcsine, arccosine and arctangent.
    private const int
        ArcSineNearOne = 0x3FEF3333,
        TwoToMinus57 = 0x3c600000,
        ArcTangentHuge = 0x44100000,
        ArcTangentSmall = 0x3fdc0000,
        TwoToMinus29 = 0x3e200000,
        ArcTangentSecondRange = 0x3ff30000,
        ArcTangentFirstRange = 0x3fe60000,
        ArcTangentThirdRange = 0x40038000;

    // UGG override: UGG7001
    // Why: the binades between y and x from which fdlibm e_atan2.c takes the limit.
    private const int
        ArcTangentBinadeLimit = 60,
        NegatedBinadeLimit = -60;

    // UGG override: UGG7001
    // Why: the cancelled bits at which the medium pi/2 reduction takes its second and third piece of pi/2.
    private const int
        SecondPieceLoss = 16,
        ThirdPieceLoss = 49;

    // UGG override: UGG7001
    // Why: the 24-bit pieces of the reduced argument and the digits the remainder kernel holds.
    private const int
        ArgumentPieces = 3,
        DigitCapacity = 20;

    /// <summary>The trigonometric domain of double: |x| up to this value is computed, beyond it (and for NaN and the infinities) the result is the canonical NaN; 2^53 is where double spacing reaches 1, as 2^24 is for single.</summary>
    // UGG override: UGG7001
    // Why: 2^53, the largest argument of the double sine, cosine and tangent; beyond it the spacing of doubles exceeds 1.
    public const double DoubleTrigDomainLimit = 9007199254740992.0;

    // UGG override: UGG7001
    // Why: the factor of fdlibm kernels, one half.
    private const double Half = 0.5;

    // pi/2 and its parts, pi and its low part.
    // UGG override: UGG7001
    // Why: pi/2 and pi with their low parts, as fdlibm splits them.
    internal const double
        PiOverTwoHigh = 1.57079632679489655800e+00,
        PiOverTwoLow = 6.12323399573676603587e-17,
        PiOverFourHigh = 7.85398163397448278999e-01,
        Pi = 3.14159265358979311600e+00,
        PiLow = 1.2246467991473531772e-16;
    // UGG override: UGG7001
    // Why: the low part of pi/4, as fdlibm splits it.
    private const double PiOverFourLow = 3.06161699786838301793e-17;

    // k_sin.c
    // UGG override: UGG7001
    // Why: the minimax coefficients of fdlibm k_sin.c.
    private const double
        Sin1 = -1.66666666666666324348e-01,
        Sin2 = 8.33333333332248946124e-03,
        Sin3 = -1.98412698298579493134e-04,
        Sin4 = 2.75573137070700676789e-06,
        Sin5 = -2.50507602534068634195e-08,
        Sin6 = 1.58969099521155010221e-10;

    // k_cos.c
    // UGG override: UGG7001
    // Why: the minimax coefficients of fdlibm k_cos.c.
    private const double
        Cos1 = 4.16666666666666019037e-02,
        Cos2 = -1.38888888888741095749e-03,
        Cos3 = 2.48015872894767294178e-05,
        Cos4 = -2.75573143513906633035e-07,
        Cos5 = 2.08757232129817482790e-09,
        Cos6 = -1.13596475577881948265e-11;

    // k_tan.c, T[0] to T[12]
    // UGG override: UGG7001
    // Why: the minimax coefficients of fdlibm k_tan.c.
    private const double
        Tan0 = 3.33333333333334091986e-01,
        Tan1 = 1.33333333333201242699e-01,
        Tan2 = 5.39682539762260521377e-02,
        Tan3 = 2.18694882948595424599e-02,
        Tan4 = 8.86323982359930005737e-03,
        Tan5 = 3.59207910759131235356e-03,
        Tan6 = 1.45620945432529025516e-03,
        Tan7 = 5.88041240820264096874e-04,
        Tan8 = 2.46463134818469906812e-04,
        Tan9 = 7.81794442939557092300e-05,
        Tan10 = 7.14072491382608190305e-05,
        Tan11 = -1.85586374855275456654e-05,
        Tan12 = 2.59073051863633712884e-05;

    // e_rem_pio2.c
    // UGG override: UGG7001
    // Why: 2/pi and the parts of pi/2 of the fdlibm argument reduction (e_rem_pio2.c).
    private const double
        TwoOverPi = 6.36619772367581382433e-01,
        PiOverTwo1 = 1.57079632673412561417e+00,
        PiOverTwo1Tail = 6.07710050650619224932e-11,
        PiOverTwo2 = 6.07710050630396597660e-11,
        PiOverTwo2Tail = 2.02226624879595063154e-21,
        PiOverTwo3 = 2.02226624871116645580e-21,
        PiOverTwo3Tail = 8.47842766036889956997e-32;
    // UGG override: UGG7001
    // Why: 2^24, the radix of the digits the remainder kernel works in.
    private const double
        Two24 = 16777216.0,
        TwoNeg24 = 5.96046447753906250000e-08;

    // e_asin.c and e_acos.c: the coefficients of R(x^2)
    private const double AsinP0 = 1.66666666666666657415e-01;
    private const double AsinP1 = -3.25565818622400915405e-01;
    private const double AsinP2 = 2.01212532134862925881e-01;
    private const double AsinP3 = -4.00555345006794114027e-02;
    private const double AsinP4 = 7.91534994289814532176e-04;
    private const double AsinP5 = 3.47933107596021167570e-05;
    private const double AsinQ1 = -2.40339491173441421878e+00;
    private const double AsinQ2 = 2.02094576023350569471e+00;
    private const double AsinQ3 = -6.88283971605453293030e-01;
    private const double AsinQ4 = 7.70381505559019352791e-02;

    // s_atan.c
    // UGG override: UGG7001
    // Why: the breakpoint values and coefficients of fdlibm s_atan.c.
    private const double
        AtanHigh0 = 4.63647609000806093515e-01,
        AtanHigh1 = 7.85398163397448278999e-01,
        AtanHigh2 = 9.82793723247329054082e-01,
        AtanHigh3 = 1.57079632679489655800e+00,
        AtanLow0 = 2.26987774529616870924e-17,
        AtanLow1 = 3.06161699786838301793e-17,
        AtanLow2 = 1.39033110312309984516e-17,
        AtanLow3 = 6.12323399573676603587e-17,
        AtanT0 = 3.33333333333329318027e-01,
        AtanT1 = -1.99999999998764832476e-01,
        AtanT2 = 1.42857142725034663711e-01,
        AtanT3 = -1.11111104054623557880e-01,
        AtanT4 = 9.09088713343650656196e-02,
        AtanT5 = -7.69187620504482999495e-02,
        AtanT6 = 6.66107313738753120669e-02,
        AtanT7 = -5.83357013379057348645e-02,
        AtanT8 = 4.97687799461593236017e-02,
        AtanT9 = -3.65315727442169155270e-02,
        AtanT10 = 1.62858201153657823623e-02;

    /// <summary>k_sin.c: sin(x + y) for |x| &lt;= pi/4, y the tail (iy = 0 when there is none).</summary>
    internal static double KernelSine(double x, double y, int iy)
    {
        var ix = MathBlockDoubleWords.High(x) & MathBlockDoubleHighWords.Magnitude;
        if (ix < TwoToMinus27)
            return x;
        var z = x * x;
        var v = z * x;
        var r = Sin2 + z * (Sin3 + z * (Sin4 + z * (Sin5 + z * Sin6)));
        if (iy == 0)
            return x + v * (Sin1 + z * r);
        return x - ((z * (Half * y - v * r) - y) - v * Sin1);
    }

    /// <summary>k_cos.c: cos(x + y) for |x| &lt;= pi/4.</summary>
    internal static double KernelCosine(double x, double y)
    {
        var ix = MathBlockDoubleWords.High(x) & MathBlockDoubleHighWords.Magnitude;
        if (ix < TwoToMinus27)
            return 1.0;
        var z = x * x;
        var r = z * (Cos1 + z * (Cos2 + z * (Cos3 + z * (Cos4 + z * (Cos5 + z * Cos6)))));
        if (ix < CosineSplit)
            return 1.0 - (Half * z - (z * r - x * y));
        double qx;
        if (ix > CosineQuarterCap)
            qx = 0.28125;
        else
            qx = MathBlockDoubleWords.FromWords(ix - 0x00200000, 0u);
        var hz = Half * z - qx;
        var a = 1.0 - qx;
        return a - (hz - (z * r - x * y));
    }

    /// <summary>k_tan.c (the fdlibm 5.3 version): tan(x + y) for iy = 1, -1 / tan(x + y) for iy = -1, |x| &lt;= pi/4.</summary>
    internal static double KernelTangent(double x, double y, int iy)
    {
        var hx = MathBlockDoubleWords.High(x);
        var ix = hx & MathBlockDoubleHighWords.Magnitude;
        double z;
        double w;
        double v;
        double s;
        if (ix < MathBlockDoubleHighWords.TwoToMinus28)
        {
            if (((ix | (int)MathBlockDoubleWords.Low(x)) | (iy + 1)) == 0)
                return 1.0 / MathBlockBits64.Abs(x);
            if (iy == TangentForm)
                return x;
            w = x + y;
            z = MathBlockDoubleWords.ClearLow(w);
            v = y - (z - x);
            var a0 = -1.0 / w;
            var t0 = MathBlockDoubleWords.ClearLow(a0);
            s = 1.0 + t0 * z;
            return t0 + a0 * (s + t0 * v);
        }

        if (ix >= TangentBigArgument)
        {
            if (hx < 0)
            {
                x = -x;
                y = -y;
            }

            z = PiOverFourHigh - x;
            w = PiOverFourLow - y;
            x = z + w;
            y = 0.0;
        }

        z = x * x;
        w = z * z;
        var r = Tan1 + w * (Tan3 + w * (Tan5 + w * (Tan7 + w * (Tan9 + w * Tan11))));
        v = z * (Tan2 + w * (Tan4 + w * (Tan6 + w * (Tan8 + w * (Tan10 + w * Tan12)))));
        s = z * x;
        r = y + z * (s * (r + v) + y);
        r += Tan0 * s;
        w = x + r;
        if (ix >= TangentBigArgument)
        {
            v = iy;
            return (1 - ((hx >> 30) & 2)) * (v - 2.0 * (x - (w * w / (w + v) - r)));
        }

        if (iy == TangentForm)
            return w;
        z = MathBlockDoubleWords.ClearLow(w);
        v = r - (z - x);
        var a = -1.0 / w;
        var t = MathBlockDoubleWords.ClearLow(a);
        s = 1.0 + t * z;
        return t + a * (s + t * v);
    }

    // The 66 words of 24 bits of 2/pi (k_rem_pio2.c ipio2); zero past the end.
    private static int TwoOverPiWord(int index)
    {
        // UGG override: UGG7001
        // Why: the case labels are the positions in the fdlibm table of the 24-bit words of 2/pi; they decide nothing.
        switch (index)
        {
            case 0: return 0xa2f983;
            case 1: return 0x6e4e44;
            case 2: return 0x1529fc;
            case 3: return 0x2757d1;
            case 4: return 0xf534dd;
            case 5: return 0xc0db62;
            case 6: return 0x95993c;
            case 7: return 0x439041;
            case 8: return 0xfe5163;
            case 9: return 0xabdebb;
            case 10: return 0xc561b7;
            case 11: return 0x246e3a;
            case 12: return 0x424dd2;
            case 13: return 0xe00649;
            case 14: return 0x2eea09;
            case 15: return 0xd1921c;
            case 16: return 0xfe1deb;
            case 17: return 0x1cb129;
            case 18: return 0xa73ee8;
            case 19: return 0x8235f5;
            case 20: return 0x2ebb44;
            case 21: return 0x84e99c;
            case 22: return 0x7026b4;
            case 23: return 0x5f7e41;
            case 24: return 0x3991d6;
            case 25: return 0x398353;
            case 26: return 0x39f49c;
            case 27: return 0x845f8b;
            case 28: return 0xbdf928;
            case 29: return 0x3b1ff8;
            case 30: return 0x97ffde;
            case 31: return 0x05980f;
            case 32: return 0xef2f11;
            case 33: return 0x8b5a0a;
            case 34: return 0x6d1f6d;
            case 35: return 0x367ecf;
            case 36: return 0x27cb09;
            case 37: return 0xb74f46;
            case 38: return 0x3f669e;
            case 39: return 0x5fea2d;
            case 40: return 0x7527ba;
            case 41: return 0xc7ebe5;
            case 42: return 0xf17b3d;
            case 43: return 0x0739f7;
            case 44: return 0x8a5292;
            case 45: return 0xea6bfb;
            case 46: return 0x5fb11f;
            case 47: return 0x8d5d08;
            case 48: return 0x560330;
            case 49: return 0x46fc7b;
            case 50: return 0x6babf0;
            case 51: return 0xcfbc20;
            case 52: return 0x9af436;
            case 53: return 0x1da9e3;
            case 54: return 0x91615e;
            case 55: return 0xe61b08;
            case 56: return 0x659985;
            case 57: return 0x5f14a0;
            case 58: return 0x68408d;
            case 59: return 0xffd880;
            case 60: return 0x4d7327;
            case 61: return 0x310606;
            case 62: return 0x1556ca;
            case 63: return 0x73a8c9;
            case 64: return 0x60e27b;
            case 65: return 0xc08c6b;
            // UGG override: UGG3103
            // Why: the switch is over the case the caller computed; the default is its last case, as fdlibm writes it.
            default:
                return 0;
        }
    }

    // k_rem_pio2.c PIo2: pi/2 in 24 bit pieces.
    private static double PiOverTwoPiece(int index)
    {
        // UGG override: UGG7001
        // Why: the case labels are the positions in the fdlibm table of the 24-bit pieces of pi/2; they decide nothing.
        switch (index)
        {
            case 0: return 1.57079625129699707031e+00;
            case 1: return 7.54978941586159635335e-08;
            case 2: return 5.39030252995776476554e-15;
            case 3: return 3.28200341580791294123e-22;
            case 4: return 1.27065575308067607349e-29;
            case 5: return 1.22933308981111328932e-36;
            case 6: return 2.73370053816464559624e-44;
            // UGG override: UGG3103
            // Why: the switch is over the case the caller computed; the default is its last case, as fdlibm writes it.
            default: return 2.16741683877804819444e-51;
        }
    }

    /// <summary>
    /// k_rem_pio2.c for double output (prec = 2, jk = 4): the argument as nx (1 to 3) pieces of 24 bits, scaled by 2^e0, reduced modulo pi/2;
    /// returns n mod 8 and the remainder as yHigh + yLow.
    /// </summary>
    internal static int KernelRemainder(double x0, double x1, double x2, int nx, int e0, out double yHigh, out double yLow)
    {
        // UGG override: UGG7001
        // Why: the number of 2/pi digits after the first that the remainder kernel takes at double precision (fdlibm).
        const int jk = 4;
        var x = new double[ArgumentPieces];
        x[0] = x0;
        x[1] = x1;
        x[2] = x2;
        var iq = new int[DigitCapacity];
        var f = new double[DigitCapacity];
        var fq = new double[DigitCapacity];
        var q = new double[DigitCapacity];
        var jx = nx - 1;
        var jv = (e0 - 3) / 24;
        if (jv < 0)
            jv = 0;
        var q0 = e0 - 24 * (jv + 1);
        var j = jv - jx;
        var m = jx + jk;
        int i;
        for (i = 0; i <= m; i++, j++)
            f[i] = j < 0 ? 0.0 : TwoOverPiWord(j);
        double fw;
        for (i = 0; i <= jk; i++)
        {
            fw = 0.0;
            for (j = 0; j <= jx; j++)
                fw += x[j] * f[jx + i - j];
            q[i] = fw;
        }

        var jz = jk;
        double z;
        int n;
        int ih;
        while (true)
        {
            z = q[jz];
            for (i = 0, j = jz; j > 0; i++, j--)
            {
                fw = (int)(TwoNeg24 * z);
                iq[i] = (int)(z - Two24 * fw);
                z = q[j - 1] + fw;
            }

            z = MathBlockBits64.ScaleB(z, q0);
            z -= 8.0 * MathBlockBits64.Floor(z * 0.125);
            n = (int)z;
            z -= n;
            ih = 0;
            if (q0 > 0)
            {
                i = iq[jz - 1] >> (24 - q0);
                n += i;
                iq[jz - 1] -= i << (24 - q0);
                ih = iq[jz - 1] >> (23 - q0);
            }
            else if (q0 == 0)
            {
                ih = iq[jz - 1] >> 23;
            }
            else if (z >= Half)
            {
                ih = FromFraction;
            }

            if (ih > 0)
            {
                n += 1;
                var carry = 0;
                for (i = 0; i < jz; i++)
                {
                    j = iq[i];
                    if (carry == 0)
                    {
                        if (j != 0)
                        {
                            carry = 1;
                            iq[i] = 0x1000000 - j;
                        }
                    }
                    else
                    {
                        iq[i] = 0xffffff - j;
                    }
                }

                if (q0 > 0)
                {
                    if (q0 == OneBitShift)
                        iq[jz - 1] &= 0x7fffff;
                    else if (q0 == TwoBitShift)
                        iq[jz - 1] &= 0x3fffff;
                }

                if (ih == FromFraction)
                {
                    z = 1.0 - z;
                    if (carry != 0)
                        z -= MathBlockBits64.ScaleB(1.0, q0);
                }
            }

            if (z == 0.0)
            {
                j = 0;
                for (i = jz - 1; i >= jk; i--)
                    j |= iq[i];
                if (j == 0)
                {
                    var k = 1;
                    while (iq[jk - k] == 0)
                        k++;
                    for (i = jz + 1; i <= jz + k; i++)
                    {
                        f[jx + i] = TwoOverPiWord(jv + i);
                        fw = 0.0;
                        for (j = 0; j <= jx; j++)
                            fw += x[j] * f[jx + i - j];
                        q[i] = fw;
                    }

                    jz += k;
                    continue;
                }
            }

            break;
        }

        if (z == 0.0)
        {
            jz -= 1;
            q0 -= 24;
            while (iq[jz] == 0)
            {
                jz--;
                q0 -= 24;
            }
        }
        else
        {
            z = MathBlockBits64.ScaleB(z, -q0);
            if (z >= Two24)
            {
                fw = (int)(TwoNeg24 * z);
                iq[jz] = (int)(z - Two24 * fw);
                jz += 1;
                q0 += 24;
                iq[jz] = (int)fw;
            }
            else
            {
                iq[jz] = (int)z;
            }
        }

        fw = MathBlockBits64.ScaleB(1.0, q0);
        for (i = jz; i >= 0; i--)
        {
            q[i] = fw * iq[i];
            fw *= TwoNeg24;
        }

        for (i = jz; i >= 0; i--)
        {
            fw = 0.0;
            for (var k = 0; k <= jk && k <= jz - i; k++)
                fw += PiOverTwoPiece(k) * q[i + k];
            fq[jz - i] = fw;
        }

        fw = 0.0;
        for (i = jz; i >= 0; i--)
            fw += fq[i];
        yHigh = ih == 0 ? fw : -fw;
        fw = fq[0] - fw;
        for (i = 1; i <= jz; i++)
            fw += fq[i];
        yLow = ih == 0 ? fw : -fw;
        return n & 7;
    }

    // The medium and large reductions of e_rem_pio2.c for |x| above pi/4: n and x - n pi/2 = yHigh + yLow, for a finite x.
    internal static int RemainderPiOverTwo(double x, out double yHigh, out double yLow)
    {
        var hx = MathBlockDoubleWords.High(x);
        var ix = hx & MathBlockDoubleHighWords.Magnitude;
        double z;
        double r0;
        double r1;
        if (ix < ThreePiOverFourHighWord)
        {
            if (hx > 0)
            {
                z = x - PiOverTwo1;
                if (ix != PiOverTwoHighWord)
                {
                    r0 = z - PiOverTwo1Tail;
                    r1 = (z - r0) - PiOverTwo1Tail;
                }
                else
                {
                    z -= PiOverTwo2;
                    r0 = z - PiOverTwo2Tail;
                    r1 = (z - r0) - PiOverTwo2Tail;
                }

                yHigh = r0;
                yLow = r1;
                return 1;
            }

            z = x + PiOverTwo1;
            if (ix != PiOverTwoHighWord)
            {
                r0 = z + PiOverTwo1Tail;
                r1 = (z - r0) + PiOverTwo1Tail;
            }
            else
            {
                z += PiOverTwo2;
                r0 = z + PiOverTwo2Tail;
                r1 = (z - r0) + PiOverTwo2Tail;
            }

            yHigh = r0;
            yLow = r1;
            return -1;
        }

        if (ix <= MediumReductionEnd)
        {
            var t = MathBlockBits64.Abs(x);
            var n = (int)(t * TwoOverPi + Half);
            var fn = (double)n;
            var r = t - fn * PiOverTwo1;
            var w = fn * PiOverTwo1Tail;
            var j = ix >> 20;
            r0 = r - w;
            var i = j - ((MathBlockDoubleWords.High(r0) >> 20) & 0x7ff);
            if (i > SecondPieceLoss)
            {
                t = r;
                w = fn * PiOverTwo2;
                r = t - w;
                w = fn * PiOverTwo2Tail - ((t - r) - w);
                r0 = r - w;
                i = j - ((MathBlockDoubleWords.High(r0) >> 20) & 0x7ff);
                if (i > ThirdPieceLoss)
                {
                    t = r;
                    w = fn * PiOverTwo3;
                    r = t - w;
                    w = fn * PiOverTwo3Tail - ((t - r) - w);
                    r0 = r - w;
                }
            }

            r1 = (r - r0) - w;
            if (hx < 0)
            {
                yHigh = -r0;
                yLow = -r1;
                return -n;
            }

            yHigh = r0;
            yLow = r1;
            return n;
        }

        // |x| > 2^19 pi/2: z = scalbn(|x|, ilogb(x) - 23), three pieces of 24 bits.
        var e0 = (ix >> 20) - 1046;
        z = MathBlockDoubleWords.FromWords(ix - (e0 << 20), MathBlockDoubleWords.Low(x));
        var t0 = (int)z;
        z = (z - t0) * Two24;
        var t1 = (int)z;
        z = (z - t1) * Two24;
        var count = 3;
        if (z == 0.0)
        {
            count = t1 == 0 ? 1 : 2;
        }

        var turns = KernelRemainder(t0, t1, z, count, e0, out r0, out r1);
        if (hx < 0)
        {
            yHigh = -r0;
            yLow = -r1;
            return -turns;
        }

        yHigh = r0;
        yLow = r1;
        return turns;
    }

    // True when the value is outside the computed domain of sin, cos and tan: not finite, or |x| above the limit.
    private static bool OutsideTrigDomain(double value) =>
        !MathBlockBits64.IsFinite(value) || MathBlockBits64.Abs(value) > DoubleTrigDomainLimit;

    /// <summary>sin(value) (fdlibm s_sin.c), for |value| up to <see cref="DoubleTrigDomainLimit"/>; the canonical NaN beyond, for NaN and for the infinities.</summary>
    public static double Sine(double value)
    {
        if (OutsideTrigDomain(value))
            return MathBlockDoubleWords.QuietNaN();
        var ix = MathBlockDoubleWords.High(value) & MathBlockDoubleHighWords.Magnitude;
        if (ix <= PiOverFourHighWord)
            return KernelSine(value, 0.0, 0);
        var n = RemainderPiOverTwo(value, out var y0, out var y1);
        switch (n & 3)
        {
            case 0: return KernelSine(y0, y1, 1);
            case QuadrantOne: return KernelCosine(y0, y1);
            case QuadrantTwo: return -KernelSine(y0, y1, 1);
            default: return -KernelCosine(y0, y1);
        }
    }

    /// <summary>cos(value) (fdlibm s_cos.c), with the domain of <see cref="Sine"/>.</summary>
    public static double Cosine(double value)
    {
        if (OutsideTrigDomain(value))
            return MathBlockDoubleWords.QuietNaN();
        var ix = MathBlockDoubleWords.High(value) & MathBlockDoubleHighWords.Magnitude;
        if (ix <= PiOverFourHighWord)
            return KernelCosine(value, 0.0);
        var n = RemainderPiOverTwo(value, out var y0, out var y1);
        switch (n & 3)
        {
            case 0: return KernelCosine(y0, y1);
            case QuadrantOne: return -KernelSine(y0, y1, 1);
            case QuadrantTwo: return -KernelCosine(y0, y1);
            default: return KernelSine(y0, y1, 1);
        }
    }

    /// <summary>tan(value) (fdlibm s_tan.c), with the domain of <see cref="Sine"/>.</summary>
    public static double Tangent(double value)
    {
        if (OutsideTrigDomain(value))
            return MathBlockDoubleWords.QuietNaN();
        var ix = MathBlockDoubleWords.High(value) & MathBlockDoubleHighWords.Magnitude;
        if (ix <= PiOverFourHighWord)
            return KernelTangent(value, 0.0, 1);
        var n = RemainderPiOverTwo(value, out var y0, out var y1);
        return KernelTangent(y0, y1, 1 - ((n & 1) << 1));
    }

    // R(z) = p(z) / q(z) of e_asin.c / e_acos.c.
    private static double AsinRational(double t)
    {
        var p = t * (AsinP0 + t * (AsinP1 + t * (AsinP2 + t * (AsinP3 + t * (AsinP4 + t * AsinP5)))));
        var q = 1.0 + t * (AsinQ1 + t * (AsinQ2 + t * (AsinQ3 + t * AsinQ4)));
        return p / q;
    }

    /// <summary>asin(value) (fdlibm e_asin.c); the canonical NaN for |value| &gt; 1 and for NaN.</summary>
    public static double ArcSine(double value)
    {
        var hx = MathBlockDoubleWords.High(value);
        var ix = hx & MathBlockDoubleHighWords.Magnitude;
        if (ix >= MathBlockDoubleHighWords.One)
        {
            if (((ix - 0x3ff00000) | (int)MathBlockDoubleWords.Low(value)) == 0)
                return value * PiOverTwoHigh + value * PiOverTwoLow;
            return MathBlockDoubleWords.QuietNaN();
        }

        if (ix < MathBlockDoubleHighWords.Half)
        {
            if (ix < TwoToMinus27)
                return value;
            var u = value * value;
            return value + value * AsinRational(u);
        }

        var w = 1.0 - MathBlockBits64.Abs(value);
        var t = w * 0.5;
        var s = MathBlockDoubleWords.SquareRoot(t);
        double result;
        if (ix >= ArcSineNearOne)
        {
            result = PiOverTwoHigh - (2.0 * (s + s * AsinRational(t)) - PiOverTwoLow);
        }
        else
        {
            w = MathBlockDoubleWords.ClearLow(s);
            var c = (t - w * w) / (s + w);
            var r = AsinRational(t);
            var p = 2.0 * s * r - (PiOverTwoLow - 2.0 * c);
            var q = PiOverFourHigh - 2.0 * w;
            result = PiOverFourHigh - (p - q);
        }

        return hx > 0 ? result : -result;
    }

    /// <summary>acos(value) (fdlibm e_acos.c); the canonical NaN for |value| &gt; 1 and for NaN.</summary>
    public static double ArcCosine(double value)
    {
        var hx = MathBlockDoubleWords.High(value);
        var ix = hx & MathBlockDoubleHighWords.Magnitude;
        if (ix >= MathBlockDoubleHighWords.One)
        {
            if (((ix - 0x3ff00000) | (int)MathBlockDoubleWords.Low(value)) == 0)
                return hx > 0 ? 0.0 : Pi + 2.0 * PiOverTwoLow;
            return MathBlockDoubleWords.QuietNaN();
        }

        if (ix < MathBlockDoubleHighWords.Half)
        {
            if (ix <= TwoToMinus57)
                return PiOverTwoHigh + PiOverTwoLow;
            var r0 = AsinRational(value * value);
            return PiOverTwoHigh - (value - (PiOverTwoLow - value * r0));
        }

        if (hx < 0)
        {
            var z0 = (1.0 + value) * 0.5;
            var s0 = MathBlockDoubleWords.SquareRoot(z0);
            var w0 = AsinRational(z0) * s0 - PiOverTwoLow;
            return Pi - 2.0 * (s0 + w0);
        }

        var z = (1.0 - value) * 0.5;
        var s = MathBlockDoubleWords.SquareRoot(z);
        var df = MathBlockDoubleWords.ClearLow(s);
        var c = (z - df * df) / (s + df);
        var w = AsinRational(z) * s + c;
        return 2.0 * (df + w);
    }

    /// <summary>atan(value) (fdlibm s_atan.c); the canonical NaN for NaN.</summary>
    public static double ArcTangent(double value)
    {
        var x = value;
        var hx = MathBlockDoubleWords.High(x);
        var ix = hx & MathBlockDoubleHighWords.Magnitude;
        if (ix >= ArcTangentHuge)
        {
            if (ix > MathBlockDoubleHighWords.Infinity || (ix == MathBlockDoubleHighWords.Infinity && MathBlockDoubleWords.Low(x) != 0u))
                return MathBlockDoubleWords.QuietNaN();
            return hx > 0 ? AtanHigh3 + AtanLow3 : -AtanHigh3 - AtanLow3;
        }

        var id = -1;
        if (ix < ArcTangentSmall)
        {
            if (ix < TwoToMinus29)
                return x;
        }
        else
        {
            x = MathBlockBits64.Abs(x);
            if (ix < ArcTangentSecondRange)
            {
                if (ix < ArcTangentFirstRange)
                {
                    id = 0;
                    x = (2.0 * x - 1.0) / (2.0 + x);
                }
                else
                {
                    id = 1;
                    x = (x - 1.0) / (x + 1.0);
                }
            }
            else if (ix < ArcTangentThirdRange)
            {
                id = 2;
                x = (x - 1.5) / (1.0 + 1.5 * x);
            }
            else
            {
                id = 3;
                x = -1.0 / x;
            }
        }

        var z = x * x;
        var w = z * z;
        var s1 = z * (AtanT0 + w * (AtanT2 + w * (AtanT4 + w * (AtanT6 + w * (AtanT8 + w * AtanT10)))));
        var s2 = w * (AtanT1 + w * (AtanT3 + w * (AtanT5 + w * (AtanT7 + w * AtanT9))));
        if (id < 0)
            return x - x * (s1 + s2);
        double high;
        double low;
        if (id == 0)
        {
            high = AtanHigh0;
            low = AtanLow0;
        }
        else if (id == 1)
        {
            high = AtanHigh1;
            low = AtanLow1;
        }
        else if (id == 2)
        {
            high = AtanHigh2;
            low = AtanLow2;
        }
        else
        {
            high = AtanHigh3;
            low = AtanLow3;
        }

        z = high - ((x * (s1 + s2) - low) - x);
        return hx < 0 ? -z : z;
    }

    /// <summary>atan2(y, x) (fdlibm e_atan2.c), the angle of the point (x, y) in (-pi, pi]; the canonical NaN if either is NaN.</summary>
    public static double ArcTangent2(double y, double x)
    {
        var hx = MathBlockDoubleWords.High(x);
        var ix = hx & MathBlockDoubleHighWords.Magnitude;
        var lx = MathBlockDoubleWords.Low(x);
        var hy = MathBlockDoubleWords.High(y);
        var iy = hy & MathBlockDoubleHighWords.Magnitude;
        var ly = MathBlockDoubleWords.Low(y);
        if (MathBlockBits64.IsNaN(x) || MathBlockBits64.IsNaN(y))
            return MathBlockDoubleWords.QuietNaN();
        if (((hx - 0x3ff00000) | (int)lx) == 0)
            return ArcTangent(y);
        var m = ((hy >> 31) & 1) | ((hx >> 30) & 2);
        if ((iy | (int)ly) == 0)
        {
            if (m == 0 || m == NegativeYPositiveX)
                return y;
            return m == PositiveYNegativeX ? Pi : -Pi;
        }

        if ((ix | (int)lx) == 0)
            return hy < 0 ? -PiOverTwoHigh : PiOverTwoHigh;
        if (ix == MathBlockDoubleHighWords.Infinity)
        {
            if (iy == MathBlockDoubleHighWords.Infinity)
            {
                if (m == 0)
                    return PiOverFourHigh;
                if (m == NegativeYPositiveX)
                    return -PiOverFourHigh;
                return m == PositiveYNegativeX ? 3.0 * PiOverFourHigh : -3.0 * PiOverFourHigh;
            }

            if (m == 0)
                return 0.0;
            if (m == NegativeYPositiveX)
                return -0.0;
            return m == PositiveYNegativeX ? Pi : -Pi;
        }

        if (iy == MathBlockDoubleHighWords.Infinity)
            return hy < 0 ? -PiOverTwoHigh : PiOverTwoHigh;
        var k = (iy - ix) >> 20;
        double z;
        if (k > ArcTangentBinadeLimit)
            z = PiOverTwoHigh + 0.5 * PiLow;
        else if (hx < 0 && k < NegatedBinadeLimit)
            z = 0.0;
        else
            z = ArcTangent(MathBlockBits64.Abs(y / x));
        if (m == 0)
            return z;
        if (m == NegativeYPositiveX)
            return MathBlockBits64.FromBits(MathBlockBits64.ToBits(z) ^ MathBlockBits64.SignMask);
        if (m == PositiveYNegativeX)
            return Pi - (z - PiLow);
        return (z - PiLow) - Pi;
    }
}
