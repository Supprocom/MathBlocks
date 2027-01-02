namespace Supprocom.MathBlocks;

// The elementary functions of 32-bit values that need more than 32 bits inside: every one is evaluated in pairs of 32-bit numbers (hi + lo), with one
// formula for the whole domain, and rounded once. Plain IEEE add, subtract, multiply and divide and integer operations only, no fused multiply-add, so
// CoreCLR and CUDA code compiled without contraction give the same bits. MathBlocks.CudaSourceGenerator transpiles this file with the scalar unit.
// The functions that need a square root take it from the caller, who has the correctly rounded one of its side.
internal static class MathBlockSingleElementary
{
    // ln 2 split so that the product of its high part with an exponent is exact, its reciprocal, the number whose addition rounds to an integer,
    // and the bit pattern of the square root of one half, where the logarithm's significand range starts.
    internal const float Ln2High = 0.693115234375f, Ln2Low = 3.19461832987e-05f, InverseLn2 = 1.44269502163f, RoundingShift = 12582912f;
    internal const int RootHalfBits = 0x3f3504f3, UpperHalfMask = -4096;
    // 2/pi as a 96-bit fraction for trigonometric range reduction.
    private const ulong TwoOverPiFirst = 0xa2f9836eul, TwoOverPiSecond = 0x4e441529ul, TwoOverPiThird = 0xfc2757d1ul;
    private const ulong TwoOverPiWord0 = 0x517cc1b7ul, TwoOverPiWord1 = 0x27220a94ul, TwoOverPiWord2 = 0xfe13abe8ul,
        TwoOverPiWord3 = 0xfa9a6ee0ul, TwoOverPiWord4 = 0x6db14accul, TwoOverPiWord5 = 0x9e21c820ul, TwoOverPiWord6 = 0xff28b1d5ul;
    // The bits in a word of 2/pi, as a count and as the mask of a position inside the word.
    private const int WordBits = 32, WordMask = 31, WordShift = 5;
    // pi/2 as a pair of singles, and the 2^-62 scale of the reduced quarter-turn fraction.
    private const float HalfPiHigh = 1.57079637051f, HalfPiLow = -4.37113900019e-08f, FractionScale = 2.16840434497e-19f;
    // IEEE single domain and saturation limits shared with the vector form: exponent scaling clamp (100), tanh clamp (10), sinh/cosh clamp (100),
    // logistic/softplus clamp (110), inverse hyperbolic shift threshold (2^100), small-argument thresholds (2^-12, 2^-25, 0.75, 2^-100), asinh/acosh
    // radicand threshold (2^12), the largest argument of the short trigonometric reduction and the first of the even floats (2^24), and power overflow/underflow product cutoff (150).
    internal const int ScaleClamp = 100, ExponentShiftThreshold = 100, ExponentShiftBits = 40, LargeInputShiftBits = 8, LogarithmLiftBits = 64;
    // Floating-point range and precision thresholds of the single-precision elementary functions.
    internal const float TanhClamp = 10f, HyperbolicClamp = 100f, LogisticClamp = 110f, RadicandThreshold = 4096f,
        LargeInputThreshold = 1.2676506002e30f, AtanhSmallThreshold = 0.000244140625f, TinyLogThreshold = 2.9802322388e-08f,
        LogarithmLiftThreshold = 7.8886090522e-31f, SmallAngleLimit = 0.75f, ExactIntegerLimit = 16777216f, PowerProductLimit = 150f;
    internal const float ExpC3 = 0.166666671634f, ExpC4 = 0.0416666679084f, ExpC5 = 0.00833333376795f,
        ExpC6 = 0.00138888892252f, ExpC7 = 0.000198412701138f, ExpC8 = 2.48015876e-05f;
    // Odd-power series coefficients of ln((1 + q/2) / (1 - q/2)), plus the low correction of 1/12.
    internal const float LogC3 = 0.0833333358169f, LogC3Low = -2.48352686e-09f, LogC5 = 0.0125000001863f,
        LogC7 = 0.00223214295693f, LogC9 = 0.000434027777f, LogC11 = 8.877840909e-05f, LogC13 = 1.87800481e-05f;
    // Taylor series coefficients for sin and cos on [-pi/4, pi/4].
    private const float SinC3 = -0.166666671634f, SinC5 = 0.00833333376795f, SinC7 = -0.000198412701138f,
        SinC9 = 2.75573188446e-06f, SinC11 = -2.50521079e-08f,
        CosC4 = 0.0416666679084f, CosC6 = -0.00138888892252f, CosC8 = 2.48015876e-05f,
        CosC10 = -2.75573188e-07f, CosC12 = 2.08767570e-09f;
    // IEEE 754 binary32 bit masks and special bit patterns.
    internal const int MagnitudeMask = 0x7fffffff, SignMask = -2147483648, QuietNaNBits = 0x7fc00000, InfinityBits = 0x7f800000,
        MantissaMask = 0x007fffff, ImplicitBit = 0x00800000, ExponentBias = 127, ExponentShift = 23, UnbiasedBaseShift = 150;
    // 64-bit fixed-point rounding bit for trigonometric quarter-turn rounding (bit 62 is one quarter turn).
    private const ulong HalfQuarterTurn = 0x2000000000000000ul;
    // Shift offsets aligning the 96-bit 2/pi product to bit 62 for exponents in [-24, 1].
    private const int TwoOverPiShift1 = 30, TwoOverPiShift2 = 2, TwoOverPiShift3 = 34, QuarterTurnBit = 62;

    private static float FromBits(int bits) => System.BitConverter.Int32BitsToSingle(bits);

    private static int ToBits(float value) => System.BitConverter.SingleToInt32Bits(value);

    private static float Magnitude(float value) => FromBits(ToBits(value) & MagnitudeMask);

    // value, which is not negative, with the sign of signSource.
    private static float Signed(float value, float signSource) => FromBits(ToBits(value) | (ToBits(signSource) & SignMask));

    internal static float QuietNaN() => FromBits(QuietNaNBits);

    private static float Infinity() => FromBits(InfinityBits);

    private static float PowerOfTwo(int exponent) => FromBits((exponent + ExponentBias) << ExponentShift);

    private static int ClampScale(int exponent)
    {
        if (exponent > ScaleClamp)
        {
            MathBlockTrace.RecordLimit(184, exponent, ScaleClamp);
            return ScaleClamp;
        }

        if (exponent < -ScaleClamp)
        {
            MathBlockTrace.RecordLimit(185, exponent, -ScaleClamp);
            return -ScaleClamp;
        }

        return exponent;
    }

    private static float ClampHyperbolic(float magnitude)
    {
        if (magnitude >= HyperbolicClamp)
        {
            MathBlockTrace.RecordBranch(188);
            return HyperbolicClamp;
        }

        return magnitude;
    }

    private static int HyperbolicExponentShift(int exponent)
    {
        if (exponent > ExponentShiftThreshold)
        {
            MathBlockTrace.RecordLimit(189, exponent, ExponentShiftThreshold);
            return ExponentShiftBits;
        }

        return 0;
    }

    private static float ClampRadicandInput(float value)
    {
        if (!(value < RadicandThreshold))
        {
            MathBlockTrace.RecordBranch(190);
            return RadicandThreshold;
        }

        return value;
    }

    private static bool IsSmallRadicand(float value)
    {
        if (!(value < RadicandThreshold))
        {
            MathBlockTrace.RecordBranch(191);
            return false;
        }

        return true;
    }

    private static int LargeInputShift(float value)
    {
        if (value > LargeInputThreshold)
        {
            MathBlockTrace.RecordBranch(192);
            return LargeInputShiftBits;
        }

        return 0;
    }

    private static float ClampLogistic(float magnitude)
    {
        if (magnitude >= LogisticClamp)
        {
            MathBlockTrace.RecordBranch(199);
            return LogisticClamp;
        }

        return magnitude;
    }

    // value * 2^exponent for exponent in [-200, 200] and value near 1: at most one of the three products rounds.
    private static float Scale(float value, int exponent)
    {
        var first = ClampScale(exponent / 2);
        var rest = exponent - first;
        var second = ClampScale(rest);
        return value * PowerOfTwo(first) * PowerOfTwo(second) * PowerOfTwo(rest - second);
    }

    private static float Sum(float a, float b, out float error)
    {
        var sum = a + b;
        var added = sum - a;
        error = (a - (sum - added)) + (b - added);
        return sum;
    }

    // The error of product = a * b.
    private static float ProductError(float a, float b, float product)
    {
        var aHigh = FromBits(ToBits(a) & UpperHalfMask);
        var bHigh = FromBits(ToBits(b) & UpperHalfMask);
        var aLow = a - aHigh;
        var bLow = b - bHigh;
        return (((aHigh * bHigh - product) + aHigh * bLow) + aLow * bHigh) + aLow * bLow;
    }

    private static float Divide(float aHigh, float aLow, float bHigh, float bLow, out float low)
    {
        var quotient = aHigh / bHigh;
        var product = quotient * bHigh;
        low = ((((aHigh - product) - ProductError(quotient, bHigh, product)) + aLow) - quotient * bLow) / bHigh;
        return quotient;
    }

    // e^(x + xLow) = 2^exponent * (1 + r + low) for x in [-200, 200].
    private static float Reduce(float x, float xLow, out float low, out int exponent)
    {
        var count = (x * InverseLn2 + RoundingShift) - RoundingShift;
        exponent = (int)count;
        float error;
        var r = Sum(x - count * Ln2High, xLow - count * Ln2Low, out error);
        var tail = ExpC3 + r * (ExpC4 + r * (ExpC5 + r * (ExpC6 + r * (ExpC7 + r * ExpC8))));
        low = (r * r) * (0.5f + r * tail) + (error + error * r);
        return r;
    }

    // e^x as 2^exponent * (high + low), high in [0.7, 1.42].
    private static float ExponentialParts(float x, float xLow, out float low, out int exponent)
    {
        float rLow;
        var r = Reduce(x, xLow, out rLow, out exponent);
        float error;
        var high = Sum(1f, r, out error);
        return Sum(high, error + rLow, out low);
    }

    // e^x - 1 as a pair, for x in [-20, 100].
    private static float ExponentialMinusOne(float x, out float low)
    {
        float rLow;
        int exponent;
        var r = Reduce(x, 0f, out rLow, out exponent);
        var scale = PowerOfTwo(exponent);
        float offsetError;
        var offset = Sum(scale, -1f, out offsetError);
        float error;
        var high = Sum(offset, scale * r, out error);
        return Sum(high, error + (offsetError + scale * rLow), out low);
    }

    // The significand step of the logarithm of (n + nLow) / (d + dLow): the exponent of the quotient and q = 2 (m - 1) / (m + 1) of its significand m,
    // so that ln = exponent ln 2 + q + q^3/12 + q^5/80 + ... The arguments are positive and finite.
    private static float LogarithmStep(float n, float nLow, float d, float dLow, out float qLow, out int exponent)
    {
        var lift = 0;
        if (n < LogarithmLiftThreshold)
        {
            MathBlockTrace.RecordBranch(186);
            lift = LogarithmLiftBits;
        }

        var liftedN = n * PowerOfTwo(lift);
        var estimate = liftedN / d;
        exponent = (ToBits(estimate) - RootHalfBits) >> ExponentShift;
        var half = exponent / 2;
        var firstScale = PowerOfTwo(-half);
        var secondScale = PowerOfTwo(half - exponent);
        var scaledN = liftedN * firstScale * secondScale;
        var scaledLow = nLow * PowerOfTwo(lift) * firstScale * secondScale;
        exponent -= lift;
        float topLow;
        var top = Sum(scaledN - d, scaledLow - dLow, out topLow);
        float bottomError;
        var bottom = Sum(scaledN, d, out bottomError);
        float bottomLow;
        bottom = Sum(bottom, bottomError + (scaledLow + dLow), out bottomLow);
        return Divide(2f * top, 2f * topLow, bottom, bottomLow, out qLow);
    }

    // ln((n + nLow) / (d + dLow)) as a pair, about 2^-30 relative.
    internal static float Logarithm(float n, float nLow, float d, float dLow, out float low)
    {
        float qLow;
        int exponent;
        var q = LogarithmStep(n, nLow, d, dLow, out qLow, out exponent);
        var square = q * q;
        var series = (q * square) * (LogC3 + square * (LogC5 + square * (LogC7 + square * (LogC9 + square * LogC11))));
        float error;
        var high = Sum(exponent * Ln2High, q, out error);
        return Sum(high, error + ((exponent * Ln2Low + qLow) + series), out low);
    }

    // ln(x) as a pair for a positive finite x, about 2^-35 relative: the cubic term of the series is carried in a pair too.
    private static float LogarithmForPower(float x, out float low)
    {
        float qLow;
        int exponent;
        var q = LogarithmStep(x, 0f, 1f, 0f, out qLow, out exponent);
        var square = q * q;
        var squareError = ProductError(q, q, square);
        var cube = q * square;
        var cubeLow = ProductError(q, square, cube) + q * squareError + 3f * square * qLow;
        var third = cube * LogC3;
        var thirdLow = ProductError(cube, LogC3, third) + cube * LogC3Low + cubeLow * LogC3;
        var rest = (cube * square) * (LogC5 + square * (LogC7 + square * (LogC9 + square * (LogC11 + square * LogC13))));
        float middleError;
        var middle = Sum(q, third, out middleError);
        float error;
        var high = Sum(exponent * Ln2High, middle, out error);
        return Sum(high, error + (middleError + (exponent * Ln2Low + (qLow + (thirdLow + rest)))), out low);
    }

    internal static float HyperbolicTangent(float value)
    {
        if (float.IsNaN(value))
            return value;
        var magnitude = Magnitude(value);
        if (magnitude >= TanhClamp)
        {
            MathBlockTrace.RecordBranch(187);
            magnitude = TanhClamp;
        }

        float mLow;
        var m = ExponentialMinusOne(2f * magnitude, out mLow);
        float denominatorError;
        var denominator = Sum(2f, m, out denominatorError);
        float qLow;
        var q = Divide(m, mLow, denominator, denominatorError + mLow, out qLow);
        return Signed(q + qLow, value);
    }

    // sinh = (e + e / (e + 1)) / 2 with e = e^|x| - 1; above 2^100 the terms are carried 2^-40 down, where the ones are nothing.
    internal static float HyperbolicSine(float value)
    {
        if (float.IsNaN(value))
            return value;
        var magnitude = ClampHyperbolic(Magnitude(value));
        float rLow;
        int exponent;
        var r = Reduce(magnitude, 0f, out rLow, out exponent);
        var shift = HyperbolicExponentShift(exponent);
        var scale = PowerOfTwo(exponent - shift);
        var one = PowerOfTwo(-shift);
        float offsetError;
        var offset = Sum(scale, -one, out offsetError);
        float error;
        var high = Sum(offset, scale * r, out error);
        float mLow;
        var m = Sum(high, error + (offsetError + scale * rLow), out mLow);
        float denominatorError;
        var denominator = Sum(m, one, out denominatorError);
        float qLow;
        var q = Divide(m, mLow, denominator, denominatorError + mLow, out qLow);
        float totalError;
        var total = Sum(m, q * one, out totalError);
        return Signed((total + (totalError + (mLow + qLow * one))) * 0.5f * PowerOfTwo(shift / 2) * PowerOfTwo(shift / 2), value);
    }

    internal static float HyperbolicCosine(float value)
    {
        if (float.IsNaN(value))
            return value;
        var magnitude = ClampHyperbolic(Magnitude(value));
        float eLow;
        int exponent;
        var e = ExponentialParts(magnitude, 0f, out eLow, out exponent);
        var shift = HyperbolicExponentShift(exponent);
        var scale = PowerOfTwo(exponent - shift - 1);
        var h = e * scale;
        var hLow = eLow * scale;
        // 1 / (4 h), carried down like h.
        var inverse = (0.25f * PowerOfTwo(-shift)) / h * PowerOfTwo(-shift);
        float error;
        var total = Sum(h, inverse, out error);
        return (total + (error + hLow)) * PowerOfTwo(shift / 2) * PowerOfTwo(shift / 2);
    }

    // 1 + value^2, the radicand of the inverse hyperbolic sine; from 2^12 on the one is below the rounding of the square and the root is the value.
    internal static float InverseHyperbolicSineRadicand(float value)
    {
        var magnitude = ClampRadicandInput(Magnitude(value));
        return 1f + magnitude * magnitude;
    }

    // asinh = ln(1 + x + x^2 / (1 + h)) with h = sqrt(1 + x^2); root is the square root of the radicand above.
    internal static float InverseHyperbolicSine(float value, float root)
    {
        var x = Magnitude(value);
        if (!(x < Infinity()))
            return value;
        var small = IsSmallRadicand(x);
        var xSmall = small ? x : 0f;
        var square = xSmall * xSmall;
        var squareError = ProductError(xSmall, xSmall, square);
        float radicandError;
        var radicand = Sum(1f, square, out radicandError);
        var rootSquare = root * root;
        var rootLow = small ? (((radicand - rootSquare) - ProductError(root, root, rootSquare)) + (radicandError + squareError)) / (2f * root) : 0f;
        var h = small ? root : x;
        float belowError;
        var below = Sum(1f, h, out belowError);
        float ratioLow;
        var ratio = Divide(x, 0f, below, belowError + rootLow, out ratioLow);
        // Everything times 2^-shift, so that 2 x does not overflow.
        var shift = LargeInputShift(x);
        var down = PowerOfTwo(-shift);
        var part = x * ratio;
        var partLow = ProductError(x * down, ratio, part * down) * PowerOfTwo(shift) + x * ratioLow;
        var one = down;
        float firstError;
        var first = Sum(x * down, part * down, out firstError);
        float totalError;
        var total = Sum(one, first, out totalError);
        float low;
        var high = Logarithm(total, totalError + (firstError + partLow * down), one, 0f, out low);
        return Signed(high + low, value);
    }

    // x^2 - 1 rounded, the radicand of the inverse hyperbolic cosine; from 2^12 on the one is below the rounding of the square.
    internal static float InverseHyperbolicCosineRadicand(float value)
    {
        var x = ClampRadicandInput(value);
        return (x - 1f) * (x + 1f);
    }

    // acosh = ln(x + sqrt(x^2 - 1)); root is the square root of the radicand above.
    internal static float InverseHyperbolicCosine(float value, float root)
    {
        if (float.IsNaN(value))
            return value;
        // The real domain of acosh(x) is x >= 1, so inputs below 1 return quiet NaN.
        if (value < 1f)
        {
            MathBlockTrace.RecordSkip(193);
            return QuietNaN();
        }

        if (!(value < Infinity()))
            return value;
        var small = IsSmallRadicand(value);
        var x = small ? value : 1f;
        float minusError;
        var minus = Sum(x, -1f, out minusError);
        float plusError;
        var plus = Sum(x, 1f, out plusError);
        var radicand = minus * plus;
        var radicandLow = ProductError(minus, plus, radicand) + (minus * plusError + minusError * plus);
        var rootSquare = root * root;
        var rootLow = small && root > 0f ? (((radicand - rootSquare) - ProductError(root, root, rootSquare)) + radicandLow) / (2f * root) : 0f;
        var h = small ? root : value;
        var shift = LargeInputShift(value);
        var down = PowerOfTwo(-shift);
        float totalError;
        var total = Sum(value * down, h * down, out totalError);
        float low;
        var high = Logarithm(total, totalError + rootLow * down, down, 0f, out low);
        return high + low;
    }

    // atanh = ln((1 + x) / (1 - x)) / 2.
    internal static float InverseHyperbolicTangent(float value)
    {
        if (float.IsNaN(value))
            return value;
        var x = Magnitude(value);
        // The real domain of atanh(x) is |x| < 1, so inputs with |x| >= 1 return quiet NaN.
        if (!(x < 1f))
        {
            MathBlockTrace.RecordSkip(194);
            return QuietNaN();
        }

        // Below 2^-12 the value is its own rounding, which the branch below returns: the logarithm would lose the last bit of a subnormal one.
        float plusError;
        var plus = Sum(1f, x, out plusError);
        float minusError;
        var minus = Sum(1f, -x, out minusError);
        float low;
        var high = Logarithm(plus, plusError, minus, minusError, out low);
        if (x < AtanhSmallThreshold)
        {
            MathBlockTrace.RecordBranch(195);
            return value;
        }

        return Signed(0.5f * (high + low), value);
    }

    // ln(1 + x); NaN and the infinities as the operation has always given them (invalid at -1 and below, and for +infinity).
    internal static float LogOnePlus(float value)
    {
        if (float.IsNaN(value))
            return value;
        // The real domain of ln(1 + x) is x > -1, so inputs at or below -1 (and +infinity) return quiet NaN.
        if (!(value > -1f) || !(value < Infinity()))
        {
            MathBlockTrace.RecordSkip(196);
            return QuietNaN();
        }

        float error;
        var total = Sum(1f, value, out error);
        float low;
        var high = Logarithm(total, error, 1f, 0f, out low);
        // Below 2^-25 the value is its own rounding, signed zeros and subnormals included.
        if (Magnitude(value) < TinyLogThreshold)
        {
            MathBlockTrace.RecordBranch(197);
            return value;
        }

        return high + low;
    }

    internal static float Logit(float probability)
    {
        if (float.IsNaN(probability))
            return probability;
        if (probability == 0f)
            return -Infinity();
        if (probability == 1f)
            return Infinity();
        // A probability lies in [0, 1], so values outside it return quiet NaN.
        if (probability < 0f || probability > 1f)
        {
            MathBlockTrace.RecordSkip(198);
            return QuietNaN();
        }

        float restError;
        var rest = Sum(1f, -probability, out restError);
        float low;
        var high = Logarithm(probability, 0f, rest, restError, out low);
        return high + low;
    }

    internal static float Logistic(float value)
    {
        if (float.IsNaN(value))
            return value;
        var magnitude = ClampLogistic(Magnitude(value));
        // z = e^-|x| = 2^exponent (e + eLow); the value is 1 / (1 + z) for x >= 0 and z / (1 + z) below, whose z is scaled in last.
        float eLow;
        int exponent;
        var e = ExponentialParts(-magnitude, 0f, out eLow, out exponent);
        var z = Scale(e, exponent);
        var zLow = Scale(eLow, exponent);
        float denominatorError;
        var denominator = Sum(1f, z, out denominatorError);
        var negative = value < 0f;
        float qLow;
        var q = Divide(negative ? e : 1f, negative ? eLow : 0f, denominator, denominatorError + zLow, out qLow);
        return Scale(q + qLow, negative ? exponent : 0);
    }

    // max(x, 0) + ln(1 + e^-|x|).
    internal static float Softplus(float value)
    {
        if (float.IsNaN(value))
            return value;
        var magnitude = ClampLogistic(Magnitude(value));
        float eLow;
        int exponent;
        var e = ExponentialParts(-magnitude, 0f, out eLow, out exponent);
        var z = Scale(e, exponent);
        var zLow = Scale(eLow, exponent);
        float error;
        var total = Sum(1f, z, out error);
        float low;
        var high = Logarithm(total, error + zLow, 1f, 0f, out low);
        // Below 2^-25 the logarithm of 1 + z is z, rounded once from e and the exponent (subnormals included).
        float tail;
        float tailLow;
        if (z < TinyLogThreshold)
        {
            MathBlockTrace.RecordBranch(200);
            tail = Scale(e + eLow, exponent);
            tailLow = 0f;
        }
        else
        {
            tail = high;
            tailLow = low;
        }

        float sumError;
        var sum = Sum(value > 0f ? value : 0f, tail, out sumError);
        return value < Infinity() ? sum + (sumError + tailLow) : value;
    }

    // significand * 2^exponent * 2/pi in quarter turns, bit 62 one quarter turn and whole turns dropped, for exponent in [1, 104] (Payne and Hanek).
    // The bits of 2/pi above position exponent - 1 give whole turns only; the 96 bits from there on give the product to about 2^-62 of a quarter turn.
    private static ulong LargeTurns(ulong significand, int exponent)
    {
        System.ReadOnlySpan<ulong> words = stackalloc ulong[7]
        {
            TwoOverPiWord0, TwoOverPiWord1, TwoOverPiWord2, TwoOverPiWord3, TwoOverPiWord4, TwoOverPiWord5, TwoOverPiWord6
        };
        var position = exponent - 1;
        var index = position >> WordShift;
        var down = WordBits - (position & WordMask);
        var first = words[index];
        var second = words[index + 1];
        var third = words[index + 2];
        var fourth = words[index + 3];
        var high = (ulong)(uint)(((first << WordBits) | second) >> down);
        var middle = (ulong)(uint)(((second << WordBits) | third) >> down);
        var low = (ulong)(uint)(((third << WordBits) | fourth) >> down);
        return ((significand * high) << WordBits) + significand * middle + ((significand * low) >> WordBits);
    }

    // |x| = quadrant * pi/2 + r + low with |r| <= pi/4, for a finite |x| >= 0.75: the significand times 2/pi in 64-bit integers, up to 2^24 with
    // 2/pi as a 96-bit fraction and beyond with the words of 2/pi that the exponent selects.
    private static float ReduceByQuarterTurns(float magnitude, out float low, out int quadrant)
    {
        if (magnitude < SmallAngleLimit)
        {
            MathBlockTrace.RecordBranch(201);
            quadrant = 0;
            low = 0f;
            return magnitude;
        }

        var bits = ToBits(magnitude);
        var significand = (ulong)((bits & MantissaMask) | ImplicitBit);
        var exponent = (bits >> ExponentShift) - UnbiasedBaseShift;
        ulong turns;
        if (magnitude > ExactIntegerLimit)
        {
            MathBlockTrace.RecordBranch(202);
            turns = LargeTurns(significand, exponent);
        }
        else
        {
            // With 0.75 <= magnitude <= 2^24, exponent is in [-24, 1], so all three shift counts stay strictly in [1, 58].
            turns = ((significand * TwoOverPiFirst) << (exponent + TwoOverPiShift1))
                + ((significand * TwoOverPiSecond) >> (TwoOverPiShift2 - exponent))
                + ((significand * TwoOverPiThird) >> (TwoOverPiShift3 - exponent));
        }

        var nearest = (turns + HalfQuarterTurn) >> QuarterTurnBit;
        var fraction = (long)(turns - (nearest << QuarterTurnBit));
        var high = (float)fraction;
        var rest = (float)(fraction - (long)high);
        high *= FractionScale;
        rest *= FractionScale;
        var product = high * HalfPiHigh;
        var error = ProductError(high, HalfPiHigh, product) + (high * HalfPiLow + rest * HalfPiHigh);
        quadrant = (int)nearest;
        return Sum(product, error, out low);
    }

    // sin(r + low) as a pair and cos(r + low) as a pair, |r| <= 0.79.
    private static float SineKernel(float r, float low, float square, out float resultLow)
    {
        var series = SinC3 + square * (SinC5 + square * (SinC7 + square * (SinC9 + square * SinC11)));
        var correction = (r * square) * series + (low - 0.5f * square * low);
        return Sum(r, correction, out resultLow);
    }

    private static float CosineKernel(float r, float low, float square, float squareError, out float resultLow)
    {
        var half = 0.5f * square;
        var leading = 1f - half;
        var series = CosC4 + square * (CosC6 + square * (CosC8 + square * (CosC10 + square * CosC12)));
        var correction = ((1f - leading) - half) + ((square * square) * series - (r * low + 0.5f * squareError));
        return Sum(leading, correction, out resultLow);
    }

    // The sine (turn 0) or cosine (turn 1) of a finite value; NaN for the infinities and NaN.
    private static float SineOrCosine(float value, int turn)
    {
        var magnitude = Magnitude(value);
        if (!(magnitude < Infinity()))
            return QuietNaN();
        float low;
        int quadrant;
        var r = ReduceByQuarterTurns(magnitude, out low, out quadrant);
        quadrant += turn;
        var square = r * r;
        var squareError = ProductError(r, r, square);
        float result;
        float resultLow;
        if ((quadrant & 1) != 0)
            result = CosineKernel(r, low, square, squareError, out resultLow);
        else
            result = SineKernel(r, low, square, out resultLow);
        var rounded = result + resultLow;
        if ((quadrant & 2) != 0)
            rounded = -rounded;
        return turn == 0 && ToBits(value) < 0 ? -rounded : rounded;
    }

    internal static float Sine(float value) => value == 0f ? value : SineOrCosine(value, 0);

    internal static float Cosine(float value) => SineOrCosine(value, 1);

    internal static float Tangent(float value)
    {
        if (value == 0f)
            return value;
        var magnitude = Magnitude(value);
        if (!(magnitude < Infinity()))
            return QuietNaN();
        float low;
        int quadrant;
        var r = ReduceByQuarterTurns(magnitude, out low, out quadrant);
        var square = r * r;
        var squareError = ProductError(r, r, square);
        float sineLow;
        var sine = SineKernel(r, low, square, out sineLow);
        float cosineLow;
        var cosine = CosineKernel(r, low, square, squareError, out cosineLow);
        var odd = (quadrant & 1) != 0;
        float qLow;
        var q = Divide(odd ? cosine : sine, odd ? cosineLow : sineLow, odd ? sine : cosine, odd ? sineLow : cosineLow, out qLow);
        var rounded = q + qLow;
        if (odd)
            rounded = -rounded;
        return ToBits(value) < 0 ? -rounded : rounded;
    }

    // IEEE 754 binary64 bit pattern for 1.0 (exponent bias 1023, zero fraction).
    private const ulong DoubleOneBits = 0x3FF0000000000000UL;

    private static float IntegerPower(float value, int exponent)
    {
        var remaining = exponent < 0 ? -exponent : exponent;
        var powerBase = MathBlockSoftDoubleCalls.FromSingle((uint)ToBits(value));
        var result = DoubleOneBits;
        while (remaining != 0)
        {
            if ((remaining & 1) != 0)
                result = MathBlockSoftDoubleCalls.Mul(result, powerBase);
            // Binary exponentiation halves the remaining integer exponent by one bit per iteration.
            remaining >>= 1;
            if (remaining != 0)
                powerBase = MathBlockSoftDoubleCalls.Mul(powerBase, powerBase);
        }

        var finalValue = exponent < 0 ? MathBlockSoftDoubleCalls.Div(DoubleOneBits, result) : result;
        return FromBits((int)MathBlockSoftDoubleCalls.ToSingle(finalValue));
    }

    // x^y. An integer exponent below 2^24 is repeated multiplication in doubles, whose error of at most |y| * 2^-53 is far below a single's last
    // place; every other exponent is e^(y ln |x|) with ln |x| in a pair. The special values are those the operation has always given.
    internal static float Power(float value, float exponent)
    {
        // The square is IntegerPower's own value: the product of two singles is exact in a double and rounds once either way.
        if (exponent == 2f)
            return value * value;
        if (Magnitude(exponent) < ExactIntegerLimit && (float)(int)exponent == exponent)
        {
            MathBlockTrace.RecordBranch(203);
            return IntegerPower(value, (int)exponent);
        }

        if (float.IsNaN(value) || float.IsNaN(exponent))
            return value == 0f ? Infinity() : QuietNaN();
        var magnitude = Magnitude(value);
        var size = Magnitude(exponent);
        var finite = size < Infinity();
        // From 2^24 on every single is an even integer.
        var whole = false;
        if (finite && size >= ExactIntegerLimit)
        {
            MathBlockTrace.RecordBranch(204);
            whole = true;
        }

        if (value < 0f && !whole)
            return QuietNaN();
        if (magnitude == 0f)
            return exponent > 0f ? 0f : Infinity();
        if (!(magnitude < Infinity()))
            return exponent > 0f ? Infinity() : 0f;

        float logarithmLow;
        var logarithm = LogarithmForPower(magnitude, out logarithmLow);
        var product = exponent * logarithm;
        float result;
        if (!(Magnitude(product) < PowerProductLimit))
        {
            MathBlockTrace.RecordBranch(205);
            // Out of the range of a single, or 1 ^ infinity, which has no value.
            result = product > 0f ? Infinity() : product < 0f ? 0f : QuietNaN();
        }
        else
        {
            var productLow = finite ? ProductError(exponent, logarithm, product) + exponent * logarithmLow : 0f;
            float eLow;
            int scale;
            var e = ExponentialParts(product, productLow, out eLow, out scale);
            result = Scale(e + eLow, scale);
        }

        return result;
    }
}
