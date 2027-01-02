namespace Supprocom.MathBlocks;

// The bit-level specification of the single-precision primitives. Every function reads the bit pattern with
// System.BitConverter.SingleToInt32Bits (the device's __float_as_int) and uses integer and bit operations only, so a result is
// the same on CoreCLR and on every device. MathBlockPrimitives
// has the same semantics, including NaN and signed zero: a NaN operand of Abs, CopySign, Truncate, Floor, Ceiling, Round and ScaleB comes back
// with its bits; Min and Max give the canonical NaN 0x7fc00000. The file holds ordinary static methods only, with no
// CSharp2CUDA type, so the tests transpile it next to their device entry points (MathBlockBitsDevice.cs).
// Cost does not depend on the value: a fixed sequence of shifts, not a loop over the bits.
internal static class MathBlockBits32
{
    public const uint SignMask = 0x8000_0000u;
    public const int
        ExponentShift = 23,
        ExponentFieldMax = 0xff,
        SmallestNormalField = 1,
        ShiftedOut = ExponentShift + 2;
    public const int Bias = 127;
    public const uint HalfBits = 0x3f00_0000u, OneBits = 0x3f80_0000u;
    public const int SmallestSubnormalExponent = SmallestNormalField - Bias - ExponentShift;
    public const uint ExponentMask = 0x7f80_0000u;
    public const uint MantissaMask = 0x007f_ffffu;
    public const uint QuietNaNBit = 0x0040_0000u;
    public const uint ImplicitBit = 0x0080_0000u;
    public const uint MagnitudeMask = 0x7fff_ffffu;
    public const uint CanonicalNaNBits = 0x7fc0_0000u;

    public static uint ToBits(float value) => (uint)System.BitConverter.SingleToInt32Bits(value);

    public static float FromBits(uint bits) => System.BitConverter.Int32BitsToSingle((int)bits);

    public static bool IsNegative(float value) => (ToBits(value) & SignMask) != 0u;

    public static bool IsNaN(float value)
    {
        var bits = ToBits(value);
        return (bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0u;
    }

    public static bool IsInfinity(float value) => (ToBits(value) & MagnitudeMask) == ExponentMask;

    public static bool IsFinite(float value) => (ToBits(value) & ExponentMask) != ExponentMask;

    public static bool IsZero(float value) => (ToBits(value) & MagnitudeMask) == 0u;

    public static bool IsSubnormal(float value)
    {
        var magnitude = ToBits(value) & MagnitudeMask;
        return magnitude != 0u && (magnitude & ExponentMask) == 0u;
    }

    // 1 for a positive value, -1 for a negative one, 0 for a zero of either sign and for NaN.
    public static int Sign(float value)
    {
        var bits = ToBits(value);
        var magnitude = bits & MagnitudeMask;
        if (magnitude == 0u || ((bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0u))
            return 0;
        return (bits & SignMask) != 0u ? -1 : 1;
    }

    public static float Abs(float value) => FromBits(ToBits(value) & MagnitudeMask);

    public static float Negate(float value) => FromBits(ToBits(value) ^ SignMask);

    public static float CopySign(float magnitude, float sign) =>
        FromBits((ToBits(magnitude) & MagnitudeMask) | (ToBits(sign) & SignMask));

    // Maps a value to an integer whose signed order is the IEEE 754 total order (-NaN, -inf, ..., -0, +0, ..., +inf, +NaN).
    public static int TotalOrderKey(float value)
    {
        var bits = System.BitConverter.SingleToInt32Bits(value);
        return bits >= 0 ? bits : bits ^ 0x7fff_ffff;
    }

    // -1, 0 or 1 by the total order: -0 is before +0, and a NaN is after +inf or before -inf by its sign.
    public static int CompareTotal(float left, float right)
    {
        var leftKey = TotalOrderKey(left);
        var rightKey = TotalOrderKey(right);
        return leftKey < rightKey ? -1 : leftKey > rightKey ? 1 : 0;
    }

    // The key of the ordinary comparison: -0 and +0 are the same value.
    private static int ValueKey(float value) => IsZero(value) ? 0 : TotalOrderKey(value);

    // The ordinary comparisons of the language: false when either operand is NaN, and -0 equals +0.
    public static bool Equal(float left, float right) =>
        !IsNaN(left) && !IsNaN(right) && ValueKey(left) == ValueKey(right);

    public static bool Less(float left, float right) =>
        !IsNaN(left) && !IsNaN(right) && ValueKey(left) < ValueKey(right);

    public static bool LessOrEqual(float left, float right) =>
        !IsNaN(left) && !IsNaN(right) && ValueKey(left) <= ValueKey(right);

    // IEEE 754-2019 minimum and maximum: a NaN operand gives the canonical NaN, and -0 is less than +0.
    public static float Min(float left, float right)
    {
        if (IsNaN(left) || IsNaN(right))
            return FromBits(CanonicalNaNBits);
        return TotalOrderKey(left) <= TotalOrderKey(right) ? left : right;
    }

    public static float Max(float left, float right)
    {
        if (IsNaN(left) || IsNaN(right))
            return FromBits(CanonicalNaNBits);
        return TotalOrderKey(left) >= TotalOrderKey(right) ? left : right;
    }

    // The biased exponent field, the mantissa field, and the value they make with a sign (the exponent and mantissa split and its inverse).
    public static int ExponentField(float value) => (int)((ToBits(value) >> ExponentShift) & 0xffu);

    public static uint MantissaField(float value) => ToBits(value) & MantissaMask;

    public static float Compose(bool negative, int exponentField, uint mantissaField) =>
        FromBits((negative ? SignMask : 0u) | ((uint)exponentField << ExponentShift) | (mantissaField & MantissaMask));

    // Number of leading zero bits of a 32-bit value, in a fixed sequence of five steps (32 for zero).
    public static int LeadingZeros(uint value)
    {
        if (value == 0u)
            return 32;
        var count = 0;
        if ((value >> 16) == 0u)
        {
            count += 16;
            value <<= 16;
        }

        if ((value >> 24) == 0u)
        {
            count += 8;
            value <<= 8;
        }

        if ((value >> 28) == 0u)
        {
            count += 4;
            value <<= 4;
        }

        if ((value >> 30) == 0u)
        {
            count += 2;
            value <<= 2;
        }

        if ((value >> 31) == 0u)
            count += 1;
        return count;
    }

    public static float Truncate(float value)
    {
        var bits = ToBits(value);
        var exponent = (int)((bits >> ExponentShift) & 0xffu) - Bias;
        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(233);
            return FromBits(bits & SignMask);
        }

        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(233);
            return value;
        }

        var fractionMask = (1u << (23 - exponent)) - 1u;
        return FromBits(bits & ~fractionMask);
    }

    public static float Floor(float value)
    {
        var bits = ToBits(value);
        var exponent = (int)((bits >> ExponentShift) & 0xffu) - Bias;
        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(233);
            return value;
        }

        var negative = (bits & SignMask) != 0u;
        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(233);
            if ((bits & MagnitudeMask) == 0u)
                return value;
            return FromBits(negative ? 0xbf80_0000u : 0u);
        }

        var unit = 1u << (23 - exponent);
        var fraction = bits & (unit - 1u);
        if (fraction == 0u)
            return value;
        var truncated = bits & ~(unit - 1u);
        return FromBits(negative ? truncated + unit : truncated);
    }

    public static float Ceiling(float value)
    {
        var bits = ToBits(value);
        var exponent = (int)((bits >> ExponentShift) & 0xffu) - Bias;
        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(233);
            return value;
        }

        var negative = (bits & SignMask) != 0u;
        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(233);
            if ((bits & MagnitudeMask) == 0u)
                return value;
            return FromBits(negative ? SignMask : 0x3f80_0000u);
        }

        var unit = 1u << (23 - exponent);
        var fraction = bits & (unit - 1u);
        if (fraction == 0u)
            return value;
        var truncated = bits & ~(unit - 1u);
        return FromBits(negative ? truncated : truncated + unit);
    }

    // Half to even; a NaN, an infinity and a value of 2^23 or more come back unchanged, and the sign of a zero result follows the argument.
    public static float Round(float value)
    {
        var bits = ToBits(value);
        var sign = bits & SignMask;
        var exponent = (int)((bits >> ExponentShift) & 0xffu) - Bias;
        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(233);
            return value;
        }

        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(233);
            // Below 0.5 and exactly 0.5 the result is zero (0 is even); above 0.5 and below 1 it is 1.
            return FromBits(exponent == -MathBlockSampleSizes.Single && (bits & MantissaMask) != 0u ? sign | OneBits : sign);
        }

        var unit = 1u << (23 - exponent);
        var half = unit >> 1;
        var fraction = bits & (unit - 1u);
        var truncated = bits & ~(unit - 1u);
        // The integer part's last bit is bit (23 - exponent) of the field, except below 2: the leading 1 itself, which is odd.
        var odd = exponent == 0 || (truncated & unit) != 0u;
        if (fraction > half || (fraction == half && odd))
            truncated += unit;
        return FromBits(truncated);
    }

    // The unbiased exponent of the leading bit: int.MaxValue for an infinity and for NaN, int.MinValue for a zero.
    public static int ILogB(float value)
    {
        var magnitude = ToBits(value) & MagnitudeMask;
        var field = (int)(magnitude >> ExponentShift);
        if (field == ExponentFieldMax)
            return int.MaxValue;
        if (field != 0)
            return field - Bias;
        if (magnitude == 0u)
            return int.MinValue;
        return 31 - LeadingZeros(magnitude) - 149;
    }

    // value * 2^exponent rounded once to nearest, ties to even, including subnormal results (IEEE 754 scaleB, C ldexp).
    // A zero, an infinity and a NaN come back unchanged.
    public static float ScaleB(float value, int exponent)
    {
        var bits = ToBits(value);
        if ((bits & MagnitudeMask) == 0u || (bits & ExponentMask) == ExponentMask)
            return value;
        var sign = bits & SignMask;
        long biased = (bits >> ExponentShift) & 0xffu;
        var significand = bits & MantissaMask;
        if (biased == 0L)
        {
            // Subnormal: shift the leading bit up to bit 23.
            var shift = LeadingZeros(significand) - 8;
            significand <<= shift;
            biased = 1L - shift;
        }
        else
        {
            significand |= ImplicitBit;
        }

        var target = biased + exponent;
        if (target >= ExponentFieldMax)
        {
            MathBlockTrace.RecordLimit(234, target, ExponentFieldMax);
            return FromBits(sign | ExponentMask);
        }

        if (target < SmallestNormalField)
        {
            MathBlockTrace.RecordBranch(235);
            // Below 2^-126 the last bit is 2^-149: keep significand >> (1 - target) and round the bits shifted out. At a shift of 25 or more the value is
            // below half of 2^-149 and rounds to zero.
            var right = 1L - target;
            if (right >= ShiftedOut)
            {
                MathBlockTrace.RecordLimit(236, right, ShiftedOut);
                return FromBits(sign);
            }

            var count = (int)right;
            var quotient = significand >> count;
            var remainder = significand & ((1u << count) - 1u);
            var halfway = 1u << (count - 1);
            if (remainder > halfway || (remainder == halfway && (quotient & 1u) != 0u))
                quotient++;
            // A carry into bit 23 gives 2^-126, whose encoding is the same bits.
            return FromBits(sign | quotient);
        }

        return FromBits(sign | ((uint)target << ExponentShift) | (significand & MantissaMask));
    }

    // value = mantissa * 2^exponent with |mantissa| in [0.5, 1); a zero, an infinity and a NaN give themselves and exponent 0.
    public static float Frexp(float value, out int exponent)
    {
        var bits = ToBits(value);
        if ((bits & MagnitudeMask) == 0u || (bits & ExponentMask) == ExponentMask)
        {
            exponent = 0;
            return value;
        }

        var field = (int)((bits >> ExponentShift) & 0xffu);
        var significand = bits & MantissaMask;
        if (field == 0)
        {
            var shift = LeadingZeros(significand) - 8;
            significand <<= shift;
            field = 1 - shift;
        }

        exponent = field - 126;
        return FromBits((bits & SignMask) | (126u << ExponentShift) | (significand & MantissaMask));
    }

    // The next value above: NaN and +inf come back unchanged, -inf gives -MaxValue, either zero gives the smallest subnormal.
    public static float NextUp(float value)
    {
        var bits = ToBits(value);
        var magnitude = bits & MagnitudeMask;
        if (((bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0u) || bits == ExponentMask)
            return value;
        if (magnitude == 0u)
            return FromBits(1u);
        return FromBits((bits & SignMask) != 0u ? bits - 1u : bits + 1u);
    }

    // The next value below: NaN and -inf come back unchanged, +inf gives MaxValue, either zero gives -(the smallest subnormal).
    public static float NextDown(float value)
    {
        var bits = ToBits(value);
        var magnitude = bits & MagnitudeMask;
        if (((bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0u) || bits == (SignMask | ExponentMask))
            return value;
        if (magnitude == 0u)
            return FromBits(SignMask | 1u);
        return FromBits((bits & SignMask) != 0u ? bits + 1u : bits - 1u);
    }
}
