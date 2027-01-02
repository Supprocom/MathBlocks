namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Frozen reference implementations of the single-precision exponential, natural logarithm and power that the catalog's scalar kernels must match bit for bit.
/// Exponential and natural logarithm freeze the pre-bit-level reductions with each primitive replaced by its bit-level reference (<see cref="MathBlockBits32"/>);
/// power freezes the pair-precision logarithm/exponential and double-precision integer-exponent reduction.
/// </summary>
internal static class MathBlockFrozenScalarReductions
{
    private const float PowerLn2High = 0.693115234375f;
    private const float PowerLn2Low = 3.19461832987e-05f;
    private const float PowerInverseLn2 = 1.44269502163f;
    private const float PowerRoundingShift = 12582912f;
    private const int PowerRootHalfBits = 0x3f3504f3;
    private const int PowerUpperHalfMask = -4096;
    private const int PowerScaleClamp = 100;
    private const int PowerLogarithmLiftBits = 64;
    private const float PowerLogarithmLiftThreshold = 7.8886090522e-31f;
    private const float PowerExactIntegerLimit = 16777216f;
    private const float PowerProductLimit = 150f;
    private const float PowerExpC3 = 0.166666671634f;
    private const float PowerExpC4 = 0.0416666679084f;
    private const float PowerExpC5 = 0.00833333376795f;
    private const float PowerExpC6 = 0.00138888892252f;
    private const float PowerExpC7 = 0.000198412701138f;
    private const float PowerExpC8 = 2.48015876e-05f;
    private const float PowerLogC3 = 0.0833333358169f;
    private const float PowerLogC3Low = -2.48352686e-09f;
    private const float PowerLogC5 = 0.0125000001863f;
    private const float PowerLogC7 = 0.00223214295693f;
    private const float PowerLogC9 = 0.000434027777f;
    private const float PowerLogC11 = 8.877840909e-05f;
    private const float PowerLogC13 = 1.87800481e-05f;

    private static float PositiveInfinity => MathBlockBits32.FromBits(0x7f80_0000u);

    private static float NegativeInfinity => MathBlockBits32.FromBits(0xff80_0000u);

    private static float QuietNaN => MathBlockBits32.FromBits(0x7fc0_0000u);

    internal static float Exponential(float value)
    {
        // Above the logarithm of the largest single the result is infinite; below the logarithm of half the smallest subnormal it is zero.
        if (value > 88.72283905206835f)
            return PositiveInfinity;
        if (value < -103.97208065307015f)
            return 0f;

        var result = ReduceExponential(value, out var exponent);
        return MathBlockBits32.ScaleB(result, exponent);
    }

    private static float ReduceExponential(float value, out int exponent)
    {
        var exponentValue = MathBlockBits32.Floor(1.44269504088896340736f * value + 0.5f);
        exponent = (int)exponentValue;
        var reduced = value - exponentValue * 0.693359375f;
        reduced -= exponentValue * -0.000212194440054690582768f;
        var square = reduced * reduced;
        var numerator = reduced * ((
            0.000126177193074810590878f * square + 0.03029944077074419613f) * square + 1f);
        var denominator = (((
            0.00000300198505138664455042f * square + 0.00252448340349684104192f) * square +
            0.227265548208155028766f) * square + 2f);
        return 1f + 2f * numerator / (denominator - numerator);
    }

    internal static float NaturalLogarithm(float value)
    {
        if (value == 0f)
            return NegativeInfinity;
        if (value < 0f || MathBlockBits32.IsNaN(value))
            return QuietNaN;
        if (MathBlockBits32.ToBits(value) == 0x7f80_0000u)
            return PositiveInfinity;

        var exponent = MathBlockBits32.ILogB(value) + 1;
        var reduced = MathBlockBits32.ScaleB(value, -exponent);
        if (reduced < 0.70710678118654752440f)
        {
            exponent--;
            reduced = 2f * reduced - 1f;
        }
        else
        {
            reduced -= 1f;
        }

        var square = reduced * reduced;
        var numerator = (((((
            0.000101875663804580931796f * reduced + 0.497494994976747001425f) * reduced +
            4.70579119878881725854f) * reduced + 14.4989225341610930846f) * reduced +
            17.9368678507819816313f) * reduced + 7.70838733755885391666f);
        var denominator = (((((
            reduced + 11.2873587189167450590f) * reduced + 45.2279145837532221105f) * reduced +
            82.9875266912776603211f) * reduced + 71.1544750618563894466f) * reduced +
            23.1251620126765340583f);
        var correction = reduced * (square * numerator / denominator);
        correction -= exponent * 0.000212194440054690582768f;
        correction -= 0.5f * square;
        return reduced + correction + exponent * 0.693359375f;
    }

    internal static float Power(float value, float exponent)
    {
        if (exponent == 2f)
            return value * value;
        if (MathBlockBits32.Abs(exponent) < PowerExactIntegerLimit && (float)(int)exponent == exponent)
            return IntegerPower(value, (int)exponent);
        if (MathBlockBits32.IsNaN(value) || MathBlockBits32.IsNaN(exponent))
            return value == 0f ? PositiveInfinity : QuietNaN;
        var magnitude = MathBlockBits32.Abs(value);
        var size = MathBlockBits32.Abs(exponent);
        var finite = size < PositiveInfinity;
        var whole = finite && size >= PowerExactIntegerLimit;
        if (value < 0f && !whole)
            return QuietNaN;
        if (magnitude == 0f)
            return exponent > 0f ? 0f : PositiveInfinity;
        if (!(magnitude < PositiveInfinity))
            return exponent > 0f ? PositiveInfinity : 0f;

        var logarithm = PowerLogarithm(magnitude, out var logarithmLow);
        var product = exponent * logarithm;
        if (!(MathBlockBits32.Abs(product) < PowerProductLimit))
            return product > 0f ? PositiveInfinity : product < 0f ? 0f : QuietNaN;

        var productLow = finite ? PowerProductError(exponent, logarithm, product) + exponent * logarithmLow : 0f;
        var e = PowerExponentialParts(product, productLow, out var eLow, out var scale);
        return PowerScale(e + eLow, scale);
    }

    private static float IntegerPower(float value, int exponent)
    {
        if (exponent == 0)
            return 1f;
        if (MathBlockBits32.IsNaN(value))
            return QuietNaN;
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

    private static float PowerOfTwo(int exponent) =>
        BitConverter.Int32BitsToSingle((exponent + MathBlockBits32.Bias) << MathBlockBits32.ExponentShift);

    private static float PowerScale(float value, int exponent)
    {
        var first = exponent / 2;
        first = first > PowerScaleClamp ? PowerScaleClamp : first < -PowerScaleClamp ? -PowerScaleClamp : first;
        var rest = exponent - first;
        var second = rest > PowerScaleClamp ? PowerScaleClamp : rest < -PowerScaleClamp ? -PowerScaleClamp : rest;
        return value * PowerOfTwo(first) * PowerOfTwo(second) * PowerOfTwo(rest - second);
    }

    private static float PowerSum(float a, float b, out float error)
    {
        var sum = a + b;
        var added = sum - a;
        error = (a - (sum - added)) + (b - added);
        return sum;
    }

    private static float PowerProductError(float a, float b, float product)
    {
        var aHigh = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(a) & PowerUpperHalfMask);
        var bHigh = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(b) & PowerUpperHalfMask);
        var aLow = a - aHigh;
        var bLow = b - bHigh;
        return (((aHigh * bHigh - product) + aHigh * bLow) + aLow * bHigh) + aLow * bLow;
    }

    private static float PowerDivide(float aHigh, float aLow, float bHigh, float bLow, out float low)
    {
        var quotient = aHigh / bHigh;
        var product = quotient * bHigh;
        low = ((((aHigh - product) - PowerProductError(quotient, bHigh, product)) + aLow) - quotient * bLow) / bHigh;
        return quotient;
    }

    private static float PowerExponentialParts(float x, float xLow, out float low, out int exponent)
    {
        var count = (x * PowerInverseLn2 + PowerRoundingShift) - PowerRoundingShift;
        exponent = (int)count;
        var r = PowerSum(x - count * PowerLn2High, xLow - count * PowerLn2Low, out var rError);
        var tail = PowerExpC3 + r * (PowerExpC4 + r * (PowerExpC5 + r * (PowerExpC6 + r * (PowerExpC7 + r * PowerExpC8))));
        var rLow = (r * r) * (0.5f + r * tail) + (rError + rError * r);
        var high = PowerSum(1f, r, out var error);
        return PowerSum(high, error + rLow, out low);
    }

    private static float PowerLogarithm(float x, out float low)
    {
        var lift = x < PowerLogarithmLiftThreshold ? PowerLogarithmLiftBits : 0;
        var lifted = x * PowerOfTwo(lift);
        var exponent = (BitConverter.SingleToInt32Bits(lifted) - PowerRootHalfBits) >> MathBlockBits32.ExponentShift;
        var half = exponent / 2;
        var scaled = lifted * PowerOfTwo(-half) * PowerOfTwo(half - exponent);
        exponent -= lift;
        var top = PowerSum(scaled - 1f, 0f, out var topLow);
        var bottom = PowerSum(scaled, 1f, out var bottomError);
        bottom = PowerSum(bottom, bottomError, out var bottomLow);
        var q = PowerDivide(2f * top, 2f * topLow, bottom, bottomLow, out var qLow);
        var square = q * q;
        var squareError = PowerProductError(q, q, square);
        var cube = q * square;
        var cubeLow = PowerProductError(q, square, cube) + q * squareError + 3f * square * qLow;
        var third = cube * PowerLogC3;
        var thirdLow = PowerProductError(cube, PowerLogC3, third) + cube * PowerLogC3Low + cubeLow * PowerLogC3;
        var rest = (cube * square) * (PowerLogC5 + square * (PowerLogC7 + square * (PowerLogC9 + square * (PowerLogC11 + square * PowerLogC13))));
        var middle = PowerSum(q, third, out var middleError);
        var high = PowerSum(exponent * PowerLn2High, middle, out var error);
        return PowerSum(high, error + (middleError + (exponent * PowerLn2Low + (qLow + (thirdLow + rest)))), out low);
    }
}
