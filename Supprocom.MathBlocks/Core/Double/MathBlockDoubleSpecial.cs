// MA0051: the two fdlibm functions are range tables of polynomial evaluations, written in their source order so each constant keeps its place.
#pragma warning disable MA0051

namespace Supprocom.MathBlocks;

// The double-precision error function and log-gamma as shared-core code: erf is fdlibm s_erf.c (four rational ranges, exp(-z^2 - 0.5625) exp(...) with
// z cleared to 21 bits for the tail) over G1's exp; lgamma is fdlibm e_lgamma_r.c (the ranges (0, 0.9], (0.9, 2), [2, 8), [8, 2^58) and beyond, the
// reflection by sin_pi for negative arguments) over G1's log and the fdlibm sine kernels of MathBlockDoubleTrigonometric. Plain static methods, no BCL Math calls,
// bit-identical on every route. Bounds: erf 2 ulp (CUDA Math API, double); lgamma 4 ulp outside the interval (-23.0001, -2.2637) of the negative arguments near the
// zeros of lgamma, where the relative error is unbounded (the CUDA Math API states that interval for the double function). Measured by MathBlockDoubleTrigPowAccuracyTests.
// NaN gives the canonical NaN (0x7ff8000000000000); lgamma is +infinity at zero, at the negative integers and at the infinities.
internal static class MathBlockDoubleSpecial
{
    // UGG override: UGG7001
    // Why: the high words of the range ends of fdlibm s_erf.c.
    private const int
        ErfPolynomialEnd = 0x3feb0000,
        ErfScaledProductEnd = 0x00800000,
        ErfNearOneEnd = 0x3ff40000,
        ErfSaturation = 0x40180000,
        ErfTailSplit = 0x4006DB6E;

    // UGG override: UGG7001
    // Why: the high words of the range ends of fdlibm e_lgamma_r.c: 1/4, 0.9 and the splits around it, 2^-70, 2^52, 8 and 2^58.
    private const int
        SinePiSmall = 0x3fd00000,
        GammaNineTenths = 0x3feccccc,
        GammaNearOneSplit = 0x3FE76944,
        GammaMiddleSplit = 0x3FCDA661,
        GammaNearTwoSplit = 0x3FFBB4C3,
        GammaUpperMiddleSplit = 0x3FF3B4C4,
        GammaTiny = 0x3b900000,
        GammaIntegers = 0x43300000,
        GammaEight = 0x40200000,
        GammaAsymptotic = 0x43900000;

    // UGG override: UGG7001
    // Why: the last octant of each branch of sin_pi.
    private const int
        SinePiCosineOctant = 2,
        SinePiSineOctant = 4,
        SinePiNegatedCosineOctant = 6;

    // UGG override: UGG7001
    // Why: the integer parts from which the product of lgamma over [2, 8) takes each further multiplier.
    private const int
        FirstFactorPart = 3,
        SecondFactorPart = 4,
        ThirdFactorPart = 5,
        FourthFactorPart = 6,
        FifthFactorPart = 7;

    // s_erf.c
    private const double ErfErx = 8.45062911510467529297e-01;
    private const double ErfEfx = 1.28379167095512586316e-01;
    private const double ErfEfx8 = 1.02703333676410069053e+00;
    private const double ErfPp0 = 1.28379167095512558561e-01;
    private const double ErfPp1 = -3.25042107247001499370e-01;
    private const double ErfPp2 = -2.84817495755985104766e-02;
    private const double ErfPp3 = -5.77027029648944159157e-03;
    private const double ErfPp4 = -2.37630166566501626084e-05;
    private const double ErfQq1 = 3.97917223959155352819e-01;
    private const double ErfQq2 = 6.50222499887672944485e-02;
    private const double ErfQq3 = 5.08130628187576562776e-03;
    private const double ErfQq4 = 1.32494738004321644526e-04;
    private const double ErfQq5 = -3.96022827877536812320e-06;
    private const double ErfPa0 = -2.36211856075265944077e-03;
    private const double ErfPa1 = 4.14856118683748331666e-01;
    private const double ErfPa2 = -3.72207876035701323847e-01;
    private const double ErfPa3 = 3.18346619901161753674e-01;
    private const double ErfPa4 = -1.10894694282396677476e-01;
    private const double ErfPa5 = 3.54783043256182359371e-02;
    private const double ErfPa6 = -2.16637559486879084300e-03;
    private const double ErfQa1 = 1.06420880400844228286e-01;
    private const double ErfQa2 = 5.40397917702171048937e-01;
    private const double ErfQa3 = 7.18286544141962662868e-02;
    private const double ErfQa4 = 1.26171219808761642112e-01;
    private const double ErfQa5 = 1.36370839120290507362e-02;
    private const double ErfQa6 = 1.19844998467991074170e-02;
    private const double ErfRa0 = -9.86494403484714822705e-03;
    private const double ErfRa1 = -6.93858572707181764372e-01;
    private const double ErfRa2 = -1.05586262253232909814e+01;
    private const double ErfRa3 = -6.23753324503260060396e+01;
    private const double ErfRa4 = -1.62396669462573470355e+02;
    private const double ErfRa5 = -1.84605092906711035994e+02;
    private const double ErfRa6 = -8.12874355063065934246e+01;
    private const double ErfRa7 = -9.81432934416914548592e+00;
    private const double ErfSa1 = 1.96512716674392571292e+01;
    private const double ErfSa2 = 1.37657754143519042600e+02;
    private const double ErfSa3 = 4.34565877475229228821e+02;
    private const double ErfSa4 = 6.45387271733267880336e+02;
    private const double ErfSa5 = 4.29008140027567833386e+02;
    private const double ErfSa6 = 1.08635005541779435134e+02;
    private const double ErfSa7 = 6.57024977031928170135e+00;
    private const double ErfSa8 = -6.04244152148580987438e-02;
    private const double ErfRb0 = -9.86494292470009928597e-03;
    private const double ErfRb1 = -7.99283237680523006574e-01;
    private const double ErfRb2 = -1.77579549177547519889e+01;
    private const double ErfRb3 = -1.60636384855821916062e+02;
    private const double ErfRb4 = -6.37566443368389627722e+02;
    private const double ErfRb5 = -1.02509513161107724954e+03;
    private const double ErfRb6 = -4.83519191608651397019e+02;
    private const double ErfSb1 = 3.03380607434824582924e+01;
    private const double ErfSb2 = 3.25792512996573918826e+02;
    private const double ErfSb3 = 1.53672958608443695994e+03;
    private const double ErfSb4 = 3.19985821950859553908e+03;
    private const double ErfSb5 = 2.55305040643316442583e+03;
    private const double ErfSb6 = 4.74528541206955367215e+02;
    private const double ErfSb7 = -2.24409524465858183362e+01;

    // e_lgamma_r.c
    private const double GammaTwo52 = 4.50359962737049600000e+15;
    private const double GammaA0 = 7.72156649015328655494e-02;
    private const double GammaA1 = 3.22467033424113591611e-01;
    private const double GammaA2 = 6.73523010531292681824e-02;
    private const double GammaA3 = 2.05808084325167332806e-02;
    private const double GammaA4 = 7.38555086081402883957e-03;
    private const double GammaA5 = 2.89051383673415629091e-03;
    private const double GammaA6 = 1.19270763183362067845e-03;
    private const double GammaA7 = 5.10069792153511336608e-04;
    private const double GammaA8 = 2.20862790713908385557e-04;
    private const double GammaA9 = 1.08011567247583939954e-04;
    private const double GammaA10 = 2.52144565451257326939e-05;
    private const double GammaA11 = 4.48640949618915160150e-05;
    private const double GammaTc = 1.46163214496836224576e+00;
    private const double GammaTf = -1.21486290535849611461e-01;
    private const double GammaTt = -3.63867699703950536541e-18;
    private const double GammaT0 = 4.83836122723810047042e-01;
    private const double GammaT1 = -1.47587722994593911752e-01;
    private const double GammaT2 = 6.46249402391333854778e-02;
    private const double GammaT3 = -3.27885410759859649565e-02;
    private const double GammaT4 = 1.79706750811820387126e-02;
    private const double GammaT5 = -1.03142241298341437450e-02;
    private const double GammaT6 = 6.10053870246291332635e-03;
    private const double GammaT7 = -3.68452016781138256760e-03;
    private const double GammaT8 = 2.2596478090061247e-03;
    private const double GammaT9 = -1.40346469989232843813e-03;
    private const double GammaT10 = 8.81081882437654011382e-04;
    private const double GammaT11 = -5.38595305356740546715e-04;
    private const double GammaT12 = 3.15632070903625950361e-04;
    private const double GammaT13 = -3.12754168375120860518e-04;
    private const double GammaT14 = 3.35529192635519073543e-04;
    private const double GammaU0 = -7.72156649015328655494e-02;
    private const double GammaU1 = 6.32827064025093366517e-01;
    private const double GammaU2 = 1.45492250137234768737e+00;
    private const double GammaU3 = 9.77717527963372745603e-01;
    private const double GammaU4 = 2.28963728064692451092e-01;
    private const double GammaU5 = 1.33810918536787660377e-02;
    private const double GammaV1 = 2.45597793713041134822e+00;
    private const double GammaV2 = 2.12848976379893395361e+00;
    private const double GammaV3 = 7.69285150456672783825e-01;
    private const double GammaV4 = 1.0422264559336913e-01;
    private const double GammaV5 = 3.21709242282423911810e-03;
    private const double GammaS0 = -7.72156649015328655494e-02;
    private const double GammaS1 = 2.14982415960608852501e-01;
    private const double GammaS2 = 3.25778796408930981787e-01;
    private const double GammaS3 = 1.46350472652464452805e-01;
    private const double GammaS4 = 2.66422703033638609560e-02;
    private const double GammaS5 = 1.84028451407337715652e-03;
    private const double GammaS6 = 3.19475326584100867617e-05;
    private const double GammaR1 = 1.39200533467621045958e+00;
    private const double GammaR2 = 7.21935547567138069525e-01;
    private const double GammaR3 = 1.71933865632803078993e-01;
    private const double GammaR4 = 1.86459191715652901344e-02;
    private const double GammaR5 = 7.77942496381893596434e-04;
    private const double GammaR6 = 7.32668430744625636189e-06;
    private const double GammaW0 = 4.18938533204672725052e-01;
    private const double GammaW1 = 8.33333333333329678849e-02;
    private const double GammaW2 = -2.77777777728775536470e-03;
    private const double GammaW3 = 7.93650558643019558500e-04;
    private const double GammaW4 = -5.95187557450339963135e-04;
    private const double GammaW5 = 8.36339918996282139126e-04;
    private const double GammaW6 = -1.63092934096575273989e-03;

    /// <summary>erf(value) (fdlibm s_erf.c): odd, exactly plus or minus one from 6 in magnitude, the canonical NaN for NaN.</summary>
    public static double ErrorFunction(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        var hx = MathBlockDoubleWords.High(value);
        var ix = hx & 0x7fffffff;
        if (ix >= MathBlockDoubleHighWords.Infinity)
            return hx >= 0 ? 1.0 : -1.0;
        var x = value;
        if (ix < ErfPolynomialEnd)
        {
            if (ix < MathBlockDoubleHighWords.TwoToMinus28)
            {
                if (ix < ErfScaledProductEnd)
                    return 0.125 * (8.0 * x + ErfEfx8 * x);
                return x + ErfEfx * x;
            }

            var z0 = x * x;
            var r0 = ErfPp0 + z0 * (ErfPp1 + z0 * (ErfPp2 + z0 * (ErfPp3 + z0 * ErfPp4)));
            var s0 = 1.0 + z0 * (ErfQq1 + z0 * (ErfQq2 + z0 * (ErfQq3 + z0 * (ErfQq4 + z0 * ErfQq5))));
            var y0 = r0 / s0;
            return x + x * y0;
        }

        if (ix < ErfNearOneEnd)
        {
            var s1 = MathBlockBits64.Abs(x) - 1.0;
            var p = ErfPa0 + s1 * (ErfPa1 + s1 * (ErfPa2 + s1 * (ErfPa3 + s1 * (ErfPa4 + s1 * (ErfPa5 + s1 * ErfPa6)))));
            var q = 1.0 + s1 * (ErfQa1 + s1 * (ErfQa2 + s1 * (ErfQa3 + s1 * (ErfQa4 + s1 * (ErfQa5 + s1 * ErfQa6)))));
            return hx >= 0 ? ErfErx + p / q : -ErfErx - p / q;
        }

        if (ix >= ErfSaturation)
            return hx >= 0 ? 1.0 : -1.0;
        x = MathBlockBits64.Abs(x);
        var s = 1.0 / (x * x);
        double rr;
        double ss;
        if (ix < ErfTailSplit)
        {
            rr = ErfRa0 + s * (ErfRa1 + s * (ErfRa2 + s * (ErfRa3 + s * (ErfRa4 + s * (ErfRa5 + s * (ErfRa6 + s * ErfRa7))))));
            ss = 1.0 + s * (ErfSa1 + s * (ErfSa2 + s * (ErfSa3 + s * (ErfSa4 + s * (ErfSa5 + s * (ErfSa6 + s * (ErfSa7 + s * ErfSa8)))))));
        }
        else
        {
            rr = ErfRb0 + s * (ErfRb1 + s * (ErfRb2 + s * (ErfRb3 + s * (ErfRb4 + s * (ErfRb5 + s * ErfRb6)))));
            ss = 1.0 + s * (ErfSb1 + s * (ErfSb2 + s * (ErfSb3 + s * (ErfSb4 + s * (ErfSb5 + s * (ErfSb6 + s * ErfSb7))))));
        }

        var zc = MathBlockDoubleWords.ClearLow(x);
        var r = MathBlockDoubleTranscendental.Exponential(-zc * zc - 0.5625)
                * MathBlockDoubleTranscendental.Exponential((zc - x) * (zc + x) + rr / ss);
        return hx >= 0 ? 1.0 - r / x : r / x - 1.0;
    }

    // pi * y as the pair (high, tail) for the kernels' tail argument: the rounding of the product and of pi itself are not lost.
    private static double PiTimes(double y, out double tail)
    {
        var high = MathBlockDoubleTrigonometric.Pi * y;
        tail = MathBlockDoubleTranscendental.TwoProductError(MathBlockDoubleTrigonometric.Pi, y, high) + MathBlockDoubleTrigonometric.PiLow * y;
        return high;
    }

    // e_lgamma_r.c sin_pi: sin(pi x) for a negative x, by the sine and cosine kernels on the reduced fraction (the kernels take pi y as a pair, which fdlibm's pi * y does not).
    private static double SinePi(double x)
    {
        var ix = 0x7fffffff & MathBlockDoubleWords.High(x);
        double tail;
        if (ix < SinePiSmall)
        {
            var small = PiTimes(x, out tail);
            return MathBlockDoubleTrigonometric.KernelSine(small, tail, 1);
        }

        var y = -x;
        var z = MathBlockBits64.Floor(y);
        int n;
        if (z != y)
        {
            y *= 0.5;
            y = 2.0 * (y - MathBlockBits64.Floor(y));
            n = (int)(y * 4.0);
        }
        else if (ix >= MathBlockDoubleHighWords.TwoTo53)
        {
            y = 0.0;
            n = 0;
        }
        else
        {
            if (ix < GammaIntegers)
                z = y + GammaTwo52;
            n = (int)(MathBlockDoubleWords.Low(z) & 1u);
            y = n;
            n <<= 2;
        }

        double argument;
        if (n == 0)
            argument = y;
        else if (n <= SinePiCosineOctant)
            argument = 0.5 - y;
        else if (n <= SinePiSineOctant)
            argument = 1.0 - y;
        else if (n <= SinePiNegatedCosineOctant)
            argument = y - 1.5;
        else
            argument = y - 2.0;
        var high = PiTimes(argument, out tail);
        double result;
        if (n == 0 || (n > SinePiCosineOctant && n <= SinePiSineOctant) || n > SinePiNegatedCosineOctant)
            result = MathBlockDoubleTrigonometric.KernelSine(high, tail, 1);
        else if (n <= SinePiCosineOctant)
            result = MathBlockDoubleTrigonometric.KernelCosine(high, tail);
        else
            result = -MathBlockDoubleTrigonometric.KernelCosine(high, tail);
        return -result;
    }

    // e_lgamma_r.c, 0 &lt; x &lt; 2, without the one and two: lgamma(x) from the three polynomial ranges around 0.9 and 1.46.
    private static double LogGammaBelowTwo(double x, int ix)
    {
        double r;
        double y;
        int i;
        if (ix <= GammaNineTenths)
        {
            r = -MathBlockDoubleTranscendental.NaturalLogarithm(x);
            if (ix >= GammaNearOneSplit)
            {
                y = 1.0 - x;
                i = 0;
            }
            else if (ix >= GammaMiddleSplit)
            {
                y = x - (GammaTc - 1.0);
                i = 1;
            }
            else
            {
                y = x;
                i = 2;
            }
        }
        else
        {
            r = 0.0;
            if (ix >= GammaNearTwoSplit)
            {
                y = 2.0 - x;
                i = 0;
            }
            else if (ix >= GammaUpperMiddleSplit)
            {
                y = x - GammaTc;
                i = 1;
            }
            else
            {
                y = x - 1.0;
                i = 2;
            }
        }

        if (i == 0)
        {
            var z = y * y;
            var p1 = GammaA0 + z * (GammaA2 + z * (GammaA4 + z * (GammaA6 + z * (GammaA8 + z * GammaA10))));
            var p2 = z * (GammaA1 + z * (GammaA3 + z * (GammaA5 + z * (GammaA7 + z * (GammaA9 + z * GammaA11)))));
            var p = y * p1 + p2;
            r += p - 0.5 * y;
        }
        else if (i == 1)
        {
            var z = y * y;
            var w = z * y;
            var p1 = GammaT0 + w * (GammaT3 + w * (GammaT6 + w * (GammaT9 + w * GammaT12)));
            var p2 = GammaT1 + w * (GammaT4 + w * (GammaT7 + w * (GammaT10 + w * GammaT13)));
            var p3 = GammaT2 + w * (GammaT5 + w * (GammaT8 + w * (GammaT11 + w * GammaT14)));
            var p = z * p1 - (GammaTt - w * (p2 + y * p3));
            r += GammaTf + p;
        }
        else
        {
            var p1 = y * (GammaU0 + y * (GammaU1 + y * (GammaU2 + y * (GammaU3 + y * (GammaU4 + y * GammaU5)))));
            var p2 = 1.0 + y * (GammaV1 + y * (GammaV2 + y * (GammaV3 + y * (GammaV4 + y * GammaV5))));
            r += -0.5 * y + p1 / p2;
        }

        return r;
    }

    // e_lgamma_r.c, 2 &lt;= x &lt; 8: lgamma(1 + s) = log(s) + lgamma(s) for the integer part, the rational range for the fraction.
    private static double LogGammaBelowEight(double x)
    {
        var i = (int)x;
        var y = x - i;
        var p = y * (GammaS0 + y * (GammaS1 + y * (GammaS2 + y * (GammaS3 + y * (GammaS4 + y * (GammaS5 + y * GammaS6))))));
        var q = 1.0 + y * (GammaR1 + y * (GammaR2 + y * (GammaR3 + y * (GammaR4 + y * (GammaR5 + y * GammaR6)))));
        var r = 0.5 * y + p / q;
        var z = 1.0;
        if (i >= FifthFactorPart)
            z *= y + 6.0;
        if (i >= FourthFactorPart)
            z *= y + 5.0;
        if (i >= ThirdFactorPart)
            z *= y + 4.0;
        if (i >= SecondFactorPart)
            z *= y + 3.0;
        if (i >= FirstFactorPart)
        {
            z *= y + 2.0;
            r += MathBlockDoubleTranscendental.NaturalLogarithm(z);
        }

        return r;
    }

    /// <summary>log|gamma(value)| (fdlibm e_lgamma_r.c, without the sign): +infinity at zero, at the negative integers and at the infinities; the canonical NaN for NaN.</summary>
    public static double LogGamma(double value)
    {
        if (MathBlockBits64.IsNaN(value))
            return MathBlockDoubleWords.QuietNaN();
        var x = value;
        var hx = MathBlockDoubleWords.High(x);
        var lx = (int)MathBlockDoubleWords.Low(x);
        var ix = hx & 0x7fffffff;
        if (ix >= MathBlockDoubleHighWords.Infinity)
            return MathBlockDoubleWords.PositiveInfinity();
        if ((ix | lx) == 0)
            return MathBlockDoubleWords.PositiveInfinity();
        if (ix < GammaTiny)
            return hx < 0 ? -MathBlockDoubleTranscendental.NaturalLogarithm(-x) : -MathBlockDoubleTranscendental.NaturalLogarithm(x);
        var nadj = 0.0;
        if (hx < 0)
        {
            if (ix >= GammaIntegers)
                return MathBlockDoubleWords.PositiveInfinity();
            var t = SinePi(x);
            if (t == 0.0)
                return MathBlockDoubleWords.PositiveInfinity();
            // nadj = log(pi / |t x|); the quotient is formed in double-double so the product, pi and the division do not each cost a rounding (fdlibm's single division measured 4.2 ulp at -2.17).
            var product = t * x;
            var productError = MathBlockDoubleTranscendental.TwoProductError(t, x, product);
            if (product < 0.0)
            {
                product = -product;
                productError = -productError;
            }

            var quotient = MathBlockDoubleParts.Divide(MathBlockDoubleTrigonometric.Pi, MathBlockDoubleTrigonometric.PiLow, product, productError, out var quotientLow);
            nadj = MathBlockDoubleTranscendental.NaturalLogarithm(quotient) + quotientLow / quotient;
            x = -x;
        }

        double r;
        if ((((ix - 0x3ff00000) | lx) == 0) || (((ix - 0x40000000) | lx) == 0))
        {
            r = 0.0;
        }
        else if (ix < MathBlockDoubleHighWords.Two)
        {
            r = LogGammaBelowTwo(x, ix);
        }
        else if (ix < GammaEight)
        {
            r = LogGammaBelowEight(x);
        }
        else if (ix < GammaAsymptotic)
        {
            var t = MathBlockDoubleTranscendental.NaturalLogarithm(x);
            var z = 1.0 / x;
            var y = z * z;
            var w = GammaW0 + z * (GammaW1 + y * (GammaW2 + y * (GammaW3 + y * (GammaW4 + y * (GammaW5 + y * GammaW6)))));
            r = (x - 0.5) * (t - 1.0) + w;
        }
        else
        {
            r = x * (MathBlockDoubleTranscendental.NaturalLogarithm(x) - 1.0);
        }

        return hx < 0 ? nadj - r : r;
    }
}
