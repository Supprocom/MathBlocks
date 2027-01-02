namespace Supprocom.MathBlocks;

// The bit-level specification of the double-precision primitives. Every function reads the bit pattern with
// System.BitConverter.DoubleToInt64Bits (the device's __double_as_longlong) and uses integer and bit operations only, so a result is
// the same on CoreCLR and on every device. The semantics are those of MathBlockPrimitives before this class existed,
// including NaN and signed zero: a NaN operand of Abs, CopySign, Truncate, Floor, Ceiling, Round and ScaleB comes back
// with its bits; Min and Max give the canonical NaN 0x7ff8000000000000. The file holds ordinary static methods only, with no
// CSharp2CUDA type: MathBlocks.CudaSourceGenerator transpiles it from its own translation unit.
// Cost does not depend on the value: the loops of the earlier code are replaced by a fixed sequence of shifts.
internal static class MathBlockBits64
{
    public const ulong SignMask = 0x8000_0000_0000_0000ul;
    public const int
        ExponentShift = 52,
        ExponentFieldMax = 0x7ff,
        SmallestNormalField = 1,
        ShiftedOut = ExponentShift + 2;
    public const int Bias = 1023;
    public const ulong
        HalfBits = 0x3fe0_0000_0000_0000ul,
        OneBits = 0x3ff0_0000_0000_0000ul;
    public const ulong ExponentMask = 0x7ff0_0000_0000_0000ul;
    public const ulong MantissaMask = 0x000f_ffff_ffff_fffful;
    public const ulong QuietNaNBit = 0x0008_0000_0000_0000ul;
    public const ulong ImplicitBit = 0x0010_0000_0000_0000ul;
    public const ulong MagnitudeMask = 0x7fff_ffff_ffff_fffful;
    public const ulong ExponentFieldBits = 0x7fful;
    public const ulong CanonicalNaNBits = 0x7ff8_0000_0000_0000ul;

    public static ulong ToBits(double value) => (ulong)System.BitConverter.DoubleToInt64Bits(value);

    public static double FromBits(ulong bits) => System.BitConverter.Int64BitsToDouble((long)bits);

    public static bool IsNegative(double value) => (ToBits(value) & SignMask) != 0ul;

    public static bool IsNaN(double value)
    {
        var bits = ToBits(value);
        return (bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0ul;
    }

    public static bool IsInfinity(double value) => (ToBits(value) & MagnitudeMask) == ExponentMask;

    public static bool IsFinite(double value) => (ToBits(value) & ExponentMask) != ExponentMask;

    public static bool IsZero(double value) => (ToBits(value) & MagnitudeMask) == 0ul;

    public static bool IsSubnormal(double value)
    {
        var magnitude = ToBits(value) & MagnitudeMask;
        return magnitude != 0ul && (magnitude & ExponentMask) == 0ul;
    }

    // 1 for a positive value, -1 for a negative one, 0 for a zero of either sign and for NaN.
    public static int Sign(double value)
    {
        var bits = ToBits(value);
        var magnitude = bits & MagnitudeMask;
        if (magnitude == 0ul || ((bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0ul))
            return 0;
        return (bits & SignMask) != 0ul ? -1 : 1;
    }

    public static double Abs(double value) => FromBits(ToBits(value) & MagnitudeMask);

    public static double Negate(double value) => FromBits(ToBits(value) ^ SignMask);

    public static double CopySign(double magnitude, double sign) =>
        FromBits((ToBits(magnitude) & MagnitudeMask) | (ToBits(sign) & SignMask));

    // Maps a value to an integer whose signed order is the IEEE 754 total order (-NaN, -inf, ..., -0, +0, ..., +inf, +NaN).
    public static long TotalOrderKey(double value)
    {
        var bits = System.BitConverter.DoubleToInt64Bits(value);
        return bits >= 0L ? bits : bits ^ 0x7fff_ffff_ffff_ffffL;
    }

    // -1, 0 or 1 by the total order: -0 is before +0, and a NaN is after +inf or before -inf by its sign.
    public static int CompareTotal(double left, double right)
    {
        var leftKey = TotalOrderKey(left);
        var rightKey = TotalOrderKey(right);
        return leftKey < rightKey ? -1 : leftKey > rightKey ? 1 : 0;
    }

    // The key of the ordinary comparison: -0 and +0 are the same value.
    private static long ValueKey(double value) => IsZero(value) ? 0L : TotalOrderKey(value);

    // The ordinary comparisons of the language: false when either operand is NaN, and -0 equals +0.
    public static bool Equal(double left, double right) =>
        !IsNaN(left) && !IsNaN(right) && ValueKey(left) == ValueKey(right);

    public static bool Less(double left, double right) =>
        !IsNaN(left) && !IsNaN(right) && ValueKey(left) < ValueKey(right);

    public static bool LessOrEqual(double left, double right) =>
        !IsNaN(left) && !IsNaN(right) && ValueKey(left) <= ValueKey(right);

    // IEEE 754-2019 minimum and maximum: a NaN operand gives the canonical NaN, and -0 is less than +0.
    public static double Min(double left, double right)
    {
        if (IsNaN(left) || IsNaN(right))
            return FromBits(CanonicalNaNBits);
        return TotalOrderKey(left) <= TotalOrderKey(right) ? left : right;
    }

    public static double Max(double left, double right)
    {
        if (IsNaN(left) || IsNaN(right))
            return FromBits(CanonicalNaNBits);
        return TotalOrderKey(left) >= TotalOrderKey(right) ? left : right;
    }

    // The biased exponent field, the mantissa field, and the value they make with a sign (the exponent and mantissa split and its inverse).
    public static int ExponentField(double value) => (int)((ToBits(value) >> ExponentShift) & ExponentFieldBits);

    public static ulong MantissaField(double value) => ToBits(value) & MantissaMask;

    public static double Compose(bool negative, int exponentField, ulong mantissaField) =>
        FromBits((negative ? SignMask : 0ul) | ((ulong)exponentField << ExponentShift) | (mantissaField & MantissaMask));

    // Number of leading zero bits of a 64-bit value, in a fixed sequence of six steps (64 for zero).
    public static int LeadingZeros(ulong value)
    {
        if (value == 0ul)
            return 64;
        var count = 0;
        if ((value >> 32) == 0ul)
        {
            count += 32;
            value <<= 32;
        }

        if ((value >> 48) == 0ul)
        {
            count += 16;
            value <<= 16;
        }

        if ((value >> 56) == 0ul)
        {
            count += 8;
            value <<= 8;
        }

        if ((value >> 60) == 0ul)
        {
            count += 4;
            value <<= 4;
        }

        if ((value >> 62) == 0ul)
        {
            count += 2;
            value <<= 2;
        }

        if ((value >> 63) == 0ul)
            count += 1;
        return count;
    }

    public static double Truncate(double value)
    {
        var bits = ToBits(value);
        var exponent = (int)((bits >> ExponentShift) & ExponentFieldBits) - Bias;
        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(237);
            return FromBits(bits & SignMask);
        }

        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(237);
            return value;
        }

        var fractionMask = (1ul << (52 - exponent)) - 1ul;
        return FromBits(bits & ~fractionMask);
    }

    public static double Floor(double value)
    {
        var bits = ToBits(value);
        var exponent = (int)((bits >> ExponentShift) & ExponentFieldBits) - Bias;
        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(237);
            return value;
        }

        var negative = (bits & SignMask) != 0ul;
        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(237);
            if ((bits & MagnitudeMask) == 0ul)
                return value;
            return FromBits(negative ? 0xbff0_0000_0000_0000ul : 0ul);
        }

        var unit = 1ul << (52 - exponent);
        var fraction = bits & (unit - 1ul);
        if (fraction == 0ul)
            return value;
        var truncated = bits & ~(unit - 1ul);
        return FromBits(negative ? truncated + unit : truncated);
    }

    public static double Ceiling(double value)
    {
        var bits = ToBits(value);
        var exponent = (int)((bits >> ExponentShift) & ExponentFieldBits) - Bias;
        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(237);
            return value;
        }

        var negative = (bits & SignMask) != 0ul;
        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(237);
            if ((bits & MagnitudeMask) == 0ul)
                return value;
            return FromBits(negative ? SignMask : OneBits);
        }

        var unit = 1ul << (52 - exponent);
        var fraction = bits & (unit - 1ul);
        if (fraction == 0ul)
            return value;
        var truncated = bits & ~(unit - 1ul);
        return FromBits(negative ? truncated : truncated + unit);
    }

    // Half to even; a NaN, an infinity and a value of 2^52 or more come back unchanged, and the sign of a zero result follows the argument.
    public static double Round(double value)
    {
        var bits = ToBits(value);
        var sign = bits & SignMask;
        var exponent = (int)((bits >> ExponentShift) & ExponentFieldBits) - Bias;
        if (exponent >= ExponentShift)
        {
            MathBlockTrace.RecordBranch(237);
            return value;
        }

        if (exponent < 0)
        {
            MathBlockTrace.RecordBranch(237);
            // Below 0.5 and exactly 0.5 the result is zero (0 is even); above 0.5 and below 1 it is 1.
            return FromBits(exponent == -MathBlockSampleSizes.Single && (bits & MantissaMask) != 0ul ? sign | OneBits : sign);
        }

        var unit = 1ul << (52 - exponent);
        var half = unit >> 1;
        var fraction = bits & (unit - 1ul);
        var truncated = bits & ~(unit - 1ul);
        // The integer part's last bit is bit (52 - exponent) of the field, except below 2: the leading 1 itself, which is odd.
        var odd = exponent == 0 || (truncated & unit) != 0ul;
        if (fraction > half || (fraction == half && odd))
            truncated += unit;
        return FromBits(truncated);
    }

    // The unbiased exponent of the leading bit: int.MaxValue for an infinity and for NaN, int.MinValue for a zero.
    public static int ILogB(double value)
    {
        var magnitude = ToBits(value) & MagnitudeMask;
        var field = (int)(magnitude >> ExponentShift);
        if (field == ExponentFieldMax)
            return int.MaxValue;
        if (field != 0)
            return field - Bias;
        if (magnitude == 0ul)
            return int.MinValue;
        return 63 - LeadingZeros(magnitude) - 1074;
    }

    // value * 2^exponent rounded once to nearest, ties to even, including subnormal results (IEEE 754 scaleB, C ldexp).
    // A zero, an infinity and a NaN come back unchanged.
    public static double ScaleB(double value, int exponent)
    {
        var bits = ToBits(value);
        if ((bits & MagnitudeMask) == 0ul || (bits & ExponentMask) == ExponentMask)
            return value;
        var sign = bits & SignMask;
        long biased = (long)((bits >> ExponentShift) & ExponentFieldBits);
        var significand = bits & MantissaMask;
        if (biased == 0L)
        {
            // Subnormal: shift the leading bit up to bit 52.
            var shift = LeadingZeros(significand) - 11;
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
            MathBlockTrace.RecordLimit(238, target, ExponentFieldMax);
            return FromBits(sign | ExponentMask);
        }

        if (target < SmallestNormalField)
        {
            MathBlockTrace.RecordBranch(239);
            // Below 2^-1022 the last bit is 2^-1074: keep significand >> (1 - target) and round the bits shifted out. At a shift of 54 or more the value is
            // below half of 2^-1074 and rounds to zero.
            var right = 1L - target;
            if (right >= ShiftedOut)
            {
                MathBlockTrace.RecordLimit(239, right, ShiftedOut);
                return FromBits(sign);
            }

            var count = (int)right;
            var quotient = significand >> count;
            var remainder = significand & ((1ul << count) - 1ul);
            var halfway = 1ul << (count - 1);
            if (remainder > halfway || (remainder == halfway && (quotient & 1ul) != 0ul))
                quotient++;
            // A carry into bit 52 gives 2^-1022, whose encoding is the same bits.
            return FromBits(sign | quotient);
        }

        return FromBits(sign | ((ulong)target << ExponentShift) | (significand & MantissaMask));
    }

    // value = mantissa * 2^exponent with |mantissa| in [0.5, 1); a zero, an infinity and a NaN give themselves and exponent 0.
    public static double Frexp(double value, out int exponent)
    {
        var bits = ToBits(value);
        if ((bits & MagnitudeMask) == 0ul || (bits & ExponentMask) == ExponentMask)
        {
            exponent = 0;
            return value;
        }

        var field = (int)((bits >> ExponentShift) & ExponentFieldBits);
        var significand = bits & MantissaMask;
        if (field == 0)
        {
            var shift = LeadingZeros(significand) - 11;
            significand <<= shift;
            field = 1 - shift;
        }

        exponent = field - 1022;
        return FromBits((bits & SignMask) | (1022ul << ExponentShift) | (significand & MantissaMask));
    }

    // The next value above: NaN and +inf come back unchanged, -inf gives -MaxValue, either zero gives the smallest subnormal.
    public static double NextUp(double value)
    {
        var bits = ToBits(value);
        var magnitude = bits & MagnitudeMask;
        if (((bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0ul) || bits == ExponentMask)
            return value;
        if (magnitude == 0ul)
            return FromBits(1ul);
        return FromBits((bits & SignMask) != 0ul ? bits - 1ul : bits + 1ul);
    }

    // The next value below: NaN and -inf come back unchanged, +inf gives MaxValue, either zero gives -(the smallest subnormal).
    public static double NextDown(double value)
    {
        var bits = ToBits(value);
        var magnitude = bits & MagnitudeMask;
        if (((bits & ExponentMask) == ExponentMask && (bits & MantissaMask) != 0ul) || bits == (SignMask | ExponentMask))
            return value;
        if (magnitude == 0ul)
            return FromBits(SignMask | 1ul);
        return FromBits((bits & SignMask) != 0ul ? bits + 1ul : bits - 1ul);
    }
}
