using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>An exact binary number, Mantissa * 2^Exponent, for the test-only high-precision reference.</summary>
internal readonly record struct HighPrecisionValue(BigInteger Mantissa, int Exponent)
{
    /// <summary>The value of one.</summary>
    public static HighPrecisionValue One => new(BigInteger.One, 0);

    /// <summary>The exact value of a finite double.</summary>
    public static HighPrecisionValue FromDouble(double value)
    {
        if (!double.IsFinite(value))
            throw new ArgumentOutOfRangeException(nameof(value), "The value must be finite.");
        var bits = (ulong)BitConverter.DoubleToInt64Bits(value);
        var field = (int)((bits >> 52) & 0x7ffu);
        var fraction = (long)(bits & 0x000f_ffff_ffff_fffful);
        var mantissa = field == 0 ? fraction : fraction | (1L << 52);
        var exponent = field == 0 ? -1074 : field - 1075;
        return new HighPrecisionValue((bits >> 63) != 0ul ? -mantissa : mantissa, exponent);
    }

    /// <summary>This value plus the other, exactly.</summary>
    public HighPrecisionValue Add(HighPrecisionValue other)
    {
        if (Mantissa.IsZero)
            return other;
        if (other.Mantissa.IsZero)
            return this;
        var exponent = Math.Min(Exponent, other.Exponent);
        return new HighPrecisionValue((Mantissa << (Exponent - exponent)) + (other.Mantissa << (other.Exponent - exponent)), exponent);
    }

    /// <summary>This value minus the other, exactly.</summary>
    public HighPrecisionValue Subtract(HighPrecisionValue other) => Add(new HighPrecisionValue(-other.Mantissa, other.Exponent));

    /// <summary>The base-2 exponent of the leading bit of the magnitude; int.MinValue for zero.</summary>
    public int LeadingExponent => Mantissa.IsZero ? int.MinValue : (int)BigInteger.Abs(Mantissa).GetBitLength() - 1 + Exponent;

    /// <summary>The value as a double with about 64 bits of precision (for error ratios, not for results).</summary>
    public double Approximate()
    {
        if (Mantissa.IsZero)
            return 0d;
        var magnitude = BigInteger.Abs(Mantissa);
        var length = (int)magnitude.GetBitLength();
        var exponent = Exponent;
        if (length > 62)
        {
            magnitude >>= length - 62;
            exponent += length - 62;
        }

        var value = Math.ScaleB((double)magnitude, exponent);
        return Mantissa.Sign < 0 ? -value : value;
    }
}
