namespace Supprocom.MathBlocks;

// The elementary functions of 32-bit values that need more than 32 bits inside: every one is evaluated in pairs of 32-bit numbers (hi + lo), with one
// formula for the whole domain, and rounded once. Plain IEEE add, subtract, multiply and divide and integer operations only, no fused multiply-add, so
// CoreCLR and CUDA code compiled without contraction give the same bits. MathBlocks.CudaSourceGenerator transpiles this file with the scalar unit.
// The functions that need a square root take it from the caller, who has the correctly rounded one of its side.
internal static class MathBlockSingleElementary
{
    // UGG override: UGG7001
    // Why: ln 2 split so that the product of its high part with an exponent is exact, its reciprocal, the number whose addition rounds to an integer,
    // and the bit pattern of the square root of one half, where the logarithm's significand range starts.
    internal const float Ln2High = 0.693115234375f, Ln2Low = 3.19461832987e-05f, InverseLn2 = 1.44269502163f, RoundingShift = 12582912f;
    // UGG override: UGG7001
    // Why: the bit pattern of the square root of one half, and the mask that keeps the upper twelve bits of a significand.
    internal const int RootHalfBits = 0x3f3504f3, UpperHalfMask = -4096;
    // UGG override: UGG7001
    // Why: 2/pi as a 96-bit fraction, and pi/2 as a pair.
    private const ulong TwoOverPiFirst = 0xa2f9836eul, TwoOverPiSecond = 0x4e441529ul, TwoOverPiThird = 0xfc2757d1ul;
    // UGG override: UGG7001
    // Why: pi/2 as a pair of singles.
    private const float HalfPiHigh = 1.57079637051f, HalfPiLow = -4.37113900019e-08f;

    private static float FromBits(int bits) => System.BitConverter.Int32BitsToSingle(bits);

    private static int ToBits(float value) => System.BitConverter.SingleToInt32Bits(value);

    private static float Magnitude(float value) => FromBits(ToBits(value) & 0x7fffffff);

    // value, which is not negative, with the sign of signSource.
    private static float Signed(float value, float signSource) => FromBits(ToBits(value) | (ToBits(signSource) & -2147483648));

    private static float QuietNaN() => FromBits(0x7fc00000);

    private static float Infinity() => FromBits(0x7f800000);

    private static float PowerOfTwo(int exponent) => FromBits((exponent + 127) << 23);

    // value * 2^exponent for exponent in [-200, 200] and value near 1: at most one of the three products rounds.
    private static float Scale(float value, int exponent)
    {
        var first = exponent / 2;
        first = first > 100 ? 100 : first < -100 ? -100 : first;
        var rest = exponent - first;
        var second = rest > 100 ? 100 : rest < -100 ? -100 : rest;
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
        var tail = 0.166666671634f + r * (0.0416666679084f + r * (0.00833333376795f + r * (0.00138888892252f + r * (0.000198412701138f + r * 2.48015876e-05f))));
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
        var lift = n < 7.8886090522e-31f ? 64 : 0;
        var liftedN = n * PowerOfTwo(lift);
        var estimate = liftedN / d;
        exponent = (ToBits(estimate) - RootHalfBits) >> 23;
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
    private static float Logarithm(float n, float nLow, float d, float dLow, out float low)
    {
        float qLow;
        int exponent;
        var q = LogarithmStep(n, nLow, d, dLow, out qLow, out exponent);
        var square = q * q;
        var series = (q * square) * (0.0833333358169f + square * (0.0125000001863f + square * (0.00223214295693f + square * (0.000434027777f + square * 8.877840909e-05f))));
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
        var third = cube * 0.0833333358169f;
        var thirdLow = ProductError(cube, 0.0833333358169f, third) + cube * -2.48352686e-09f + cubeLow * 0.0833333358169f;
        var rest = (cube * square) * (0.0125000001863f + square * (0.00223214295693f + square * (0.000434027777f + square * (8.877840909e-05f + square * 1.87800481e-05f))));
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
        magnitude = magnitude < 10f ? magnitude : 10f;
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
        var magnitude = Magnitude(value);
        magnitude = magnitude < 100f ? magnitude : 100f;
        float rLow;
        int exponent;
        var r = Reduce(magnitude, 0f, out rLow, out exponent);
        var shift = exponent > 100 ? 40 : 0;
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
        var magnitude = Magnitude(value);
        magnitude = magnitude < 100f ? magnitude : 100f;
        float eLow;
        int exponent;
        var e = ExponentialParts(magnitude, 0f, out eLow, out exponent);
        var shift = exponent > 100 ? 40 : 0;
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
        var magnitude = Magnitude(value);
        magnitude = magnitude < 4096f ? magnitude : 4096f;
        return 1f + magnitude * magnitude;
    }

    // asinh = ln(1 + x + x^2 / (1 + h)) with h = sqrt(1 + x^2); root is the square root of the radicand above.
    internal static float InverseHyperbolicSine(float value, float root)
    {
        var x = Magnitude(value);
        if (!(x < Infinity()))
            return value;
        var small = x < 4096f;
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
        var shift = x > 1.2676506002e30f ? 8 : 0;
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
        var x = value < 4096f ? value : 4096f;
        return (x - 1f) * (x + 1f);
    }

    // acosh = ln(x + sqrt(x^2 - 1)); root is the square root of the radicand above.
    internal static float InverseHyperbolicCosine(float value, float root)
    {
        if (float.IsNaN(value))
            return value;
        if (value < 1f)
            return QuietNaN();
        if (!(value < Infinity()))
            return value;
        var small = value < 4096f;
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
        var shift = value > 1.2676506002e30f ? 8 : 0;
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
        if (!(x < 1f))
            return QuietNaN();
        // Below 2^-12 the value is its own rounding, which the last line returns: the logarithm would lose the last bit of a subnormal one.
        float plusError;
        var plus = Sum(1f, x, out plusError);
        float minusError;
        var minus = Sum(1f, -x, out minusError);
        float low;
        var high = Logarithm(plus, plusError, minus, minusError, out low);
        return x < 0.000244140625f ? value : Signed(0.5f * (high + low), value);
    }

    // ln(1 + x); NaN and the infinities as the operation has always given them (invalid at -1 and below, and for +infinity).
    internal static float LogOnePlus(float value)
    {
        if (float.IsNaN(value))
            return value;
        if (!(value > -1f) || !(value < Infinity()))
            return QuietNaN();
        float error;
        var total = Sum(1f, value, out error);
        float low;
        var high = Logarithm(total, error, 1f, 0f, out low);
        // Below 2^-25 the value is its own rounding, signed zeros and subnormals included.
        return Magnitude(value) < 2.9802322388e-08f ? value : high + low;
    }

    internal static float Logit(float probability)
    {
        if (float.IsNaN(probability))
            return probability;
        if (probability == 0f)
            return -Infinity();
        if (probability == 1f)
            return Infinity();
        if (probability < 0f || probability > 1f)
            return QuietNaN();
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
        var magnitude = Magnitude(value);
        magnitude = magnitude < 110f ? magnitude : 110f;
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
        var magnitude = Magnitude(value);
        magnitude = magnitude < 110f ? magnitude : 110f;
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
        var tail = z < 2.9802322388e-08f ? Scale(e + eLow, exponent) : high;
        var tailLow = z < 2.9802322388e-08f ? 0f : low;
        float sumError;
        var sum = Sum(value > 0f ? value : 0f, tail, out sumError);
        return value < Infinity() ? sum + (sumError + tailLow) : value;
    }

    // |x| = quadrant * pi/2 + r + low with |r| <= pi/4, for 0.75 < |x| <= 2^24: the significand times 2/pi as a 96-bit fraction, in 64-bit integers.
    private static float ReduceByQuarterTurns(float magnitude, out float low, out int quadrant)
    {
        var bits = ToBits(magnitude);
        var significand = (ulong)((bits & 0x007fffff) | 0x00800000);
        var exponent = (bits >> 23) - 150;
        // The fraction of x * 2/pi / 4 as a 64-bit fixed point number: bit 62 is one quarter turn. exponent is in [-24, 1].
        var turns = ((significand * TwoOverPiFirst) << (exponent + 30))
            + ((significand * TwoOverPiSecond) >> (2 - exponent))
            + ((significand * TwoOverPiThird) >> (34 - exponent));
        var nearest = (turns + 0x2000000000000000ul) >> 62;
        var fraction = (long)(turns - (nearest << 62));
        var high = (float)fraction;
        var rest = (float)(fraction - (long)high);
        high *= 2.16840434497e-19f;
        rest *= 2.16840434497e-19f;
        var product = high * HalfPiHigh;
        var error = ProductError(high, HalfPiHigh, product) + (high * HalfPiLow + rest * HalfPiHigh);
        var small = magnitude < 0.75f;
        quadrant = small ? 0 : (int)nearest;
        float rLow;
        var r = Sum(product, error, out rLow);
        low = small ? 0f : rLow;
        return small ? magnitude : r;
    }

    // sin(r + low) as a pair and cos(r + low) as a pair, |r| <= 0.79.
    private static float SineKernel(float r, float low, float square, out float resultLow)
    {
        var series = -0.166666671634f + square * (0.00833333376795f + square * (-0.000198412701138f + square * (2.75573188446e-06f + square * -2.50521079e-08f)));
        var correction = (r * square) * series + (low - 0.5f * square * low);
        return Sum(r, correction, out resultLow);
    }

    private static float CosineKernel(float r, float low, float square, float squareError, out float resultLow)
    {
        var half = 0.5f * square;
        var leading = 1f - half;
        var series = 0.0416666679084f + square * (-0.00138888892252f + square * (2.48015876e-05f + square * (-2.75573188e-07f + square * 2.08767570e-09f)));
        var correction = ((1f - leading) - half) + ((square * square) * series - (r * low + 0.5f * squareError));
        return Sum(leading, correction, out resultLow);
    }

    // The sine (turn 0) or cosine (turn 1) of value, |value| <= 2^24; NaN beyond.
    private static float SineOrCosine(float value, int turn)
    {
        var magnitude = Magnitude(value);
        if (!(magnitude <= 16777216f))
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
        if (!(magnitude <= 16777216f))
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

    private static float IntegerPower(float value, int exponent)
    {
        var remaining = exponent < 0 ? -exponent : exponent;
        double powerBase = value;
        var result = 1.0;
        while (remaining != 0)
        {
            if ((remaining & 1) != 0)
                result *= powerBase;
            remaining >>= 1;
            if (remaining != 0)
                powerBase *= powerBase;
        }

        return (float)(exponent < 0 ? 1.0 / result : result);
    }

    // x^y. An integer exponent below 2^24 is repeated multiplication in doubles, whose error of at most |y| * 2^-53 is far below a single's last
    // place; every other exponent is e^(y ln |x|) with ln |x| in a pair. The special values are those the operation has always given.
    internal static float Power(float value, float exponent)
    {
        // The square is IntegerPower's own value: the product of two singles is exact in a double and rounds once either way.
        if (exponent == 2f)
            return value * value;
        if (Magnitude(exponent) < 16777216f && (float)(int)exponent == exponent)
            return IntegerPower(value, (int)exponent);
        if (float.IsNaN(value) || float.IsNaN(exponent))
            return value == 0f ? Infinity() : QuietNaN();
        var magnitude = Magnitude(value);
        var size = Magnitude(exponent);
        var finite = size < Infinity();
        // From 2^24 on every single is an even integer.
        var whole = finite && size >= 16777216f;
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
        if (!(Magnitude(product) < 150f))
        {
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
