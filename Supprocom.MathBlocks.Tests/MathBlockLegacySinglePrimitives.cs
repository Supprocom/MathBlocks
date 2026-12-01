namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The single-precision primitives of MathBlockPrimitives as they were before the bit-level versions (feat/precision-modes d91a766), copied unchanged
/// except that the pointer reinterpretation is BitConverter. It is the byte-exact oracle the bit-level reference is proven against, and a candidate
/// of the choice table.
/// </summary>
internal static class MathBlockLegacySinglePrimitives
{
    public static float NaN => FromBits(0x7fc0_0000u);

    public static float Abs(float value) => FromBits(ToBits(value) & 0x7fff_ffffu);

    public static float CopySign(float magnitude, float sign) =>
        FromBits((ToBits(magnitude) & 0x7fff_ffffu) | (ToBits(sign) & 0x8000_0000u));

    public static int Sign(float value) => value > 0f ? 1 : value < 0f ? -1 : 0;

    // IEEE 754-2019 minimum and maximum: a NaN operand gives NaN, and -0 is less than +0.
    public static float Min(float left, float right)
    {
        if (IsNaN(left) || IsNaN(right))
            return NaN;
        if (left < right)
            return left;
        if (right < left)
            return right;
        if (left == 0f)
            return IsNegative(left) ? left : right;
        return left;
    }


    public static float Max(float left, float right)
    {
        if (IsNaN(left) || IsNaN(right))
            return NaN;
        if (left > right)
            return left;
        if (right > left)
            return right;
        if (left == 0f)
            return IsNegative(left) ? right : left;
        return left;
    }


    public static float Truncate(float value)
    {
        var bits = ToBits(value);
        var exponent = (int)((bits >> 23) & 0xffu) - 127;
        if (exponent < 0)
            return FromBits(bits & 0x8000_0000u);
        if (exponent >= 23)
            return value;
        var fractionMask = (1u << (23 - exponent)) - 1u;
        return FromBits(bits & ~fractionMask);
    }

    public static float Floor(float value)
    {
        var truncated = Truncate(value);
        return value < truncated ? truncated - 1f : truncated;
    }

    public static float Ceiling(float value)
    {
        var truncated = Truncate(value);
        return value > truncated ? truncated + 1f : truncated;
    }

    public static float Round(float value)
    {
        if (!IsFinite(value) || Abs(value) >= 8_388_608f)
            return value;
        var magnitude = Abs(value);
        var integral = Truncate(magnitude);
        var fraction = magnitude - integral;
        if (fraction > 0.5f || (fraction == 0.5f && (((long)integral & 1L) != 0L)))
            integral += 1f;
        return CopySign(integral, value);
    }

    public static int ILogB(float value)
    {
        var bits = ToBits(Abs(value));
        var exponent = (int)((bits >> 23) & 0xffu);
        var fraction = bits & 0x007f_ffffu;
        if (exponent != 0)
            return exponent == 0xff ? int.MaxValue : exponent - 127;
        if (fraction == 0u)
            return int.MinValue;
        var result = -126;
        while ((fraction & 0x0080_0000u) == 0u)
        {
            fraction <<= 1;
            result--;
        }
        return result;
    }

    // value * 2^exponent rounded once to nearest, ties to even (IEEE 754 scaleB, C ldexp), including subnormal
    // results: the significand is shifted to the result's last bit and rounded there.
    public static float ScaleB(float value, int exponent)
    {
        if (value == 0f || !IsFinite(value))
            return value;
        var bits = ToBits(value);
        var sign = bits & 0x8000_0000u;
        var biased = (long)((bits >> 23) & 0xffu);
        var significand = bits & 0x007f_ffffu;
        if (biased == 0L)
        {
            // Subnormal input: normalize so the leading bit is bit 23.
            biased = 1L;
            while ((significand & 0x0080_0000u) == 0u)
            {
                significand <<= 1;
                biased--;
            }
        }
        else
        {
            significand |= 0x0080_0000u;
        }

        // value = significand * 2^(biased - 150); the result's biased exponent is biased + exponent.
        var target = biased + exponent;
        if (target >= 0xffL)
            return FromBits(sign | 0x7f80_0000u);
        if (target >= 1L)
            return FromBits(sign | ((uint)target << 23) | (significand & 0x007f_ffffu));

        // Below 2^-126 the last bit is 2^-149: keep significand >> (1 - target) and round the bits shifted out.
        // At a shift of 25 or more the value is below half of 2^-149 and rounds to zero.
        var shift = 1L - target;
        if (shift >= 25L)
            return FromBits(sign);
        var quotient = significand >> (int)shift;
        var remainder = significand & ((1u << (int)shift) - 1u);
        var half = 1u << (int)(shift - 1L);
        if (remainder > half || (remainder == half && (quotient & 1u) != 0u))
            quotient++;
        // A carry into bit 23 gives 2^-126, whose encoding is the same bits.
        return FromBits(sign | quotient);
    }

    public static bool IsFinite(float value) =>
        (ToBits(value) & 0x7f80_0000u) != 0x7f80_0000u;

    public static bool IsNaN(float value) =>
        (ToBits(value) & 0x7fff_ffffu) > 0x7f80_0000u;


    private static bool IsNegative(float value) => (ToBits(value) & 0x8000_0000u) != 0u;
    private static uint ToBits(float value) => BitConverter.SingleToUInt32Bits(value);
    private static float FromBits(uint value) => BitConverter.UInt32BitsToSingle(value);
}
