namespace Supprocom.MathBlocks;

// The word-level view of a double that the fdlibm ports use (the high word is the sign, the exponent and 20 mantissa bits; the low word the other 32),
// and the one correctly rounded square root of the double family. Plain static methods over bit patterns, so they transpile and give the same bits on every route.
internal static class MathBlockDoubleWords
{
    /// <summary>The high 32 bits of the pattern, as fdlibm's __HI.</summary>
    public static int High(double value) => (int)(MathBlockBits64.ToBits(value) >> 32);

    /// <summary>The low 32 bits of the pattern, as fdlibm's __LO.</summary>
    public static uint Low(double value) => (uint)MathBlockBits64.ToBits(value);

    /// <summary>The value with its high word replaced.</summary>
    public static double WithHigh(double value, int high) =>
        MathBlockBits64.FromBits(((ulong)(uint)high << 32) | (MathBlockBits64.ToBits(value) & 0xffff_fffful));

    /// <summary>The value with its low word replaced.</summary>
    public static double WithLow(double value, uint low) =>
        MathBlockBits64.FromBits((MathBlockBits64.ToBits(value) & 0xffff_ffff_0000_0000ul) | low);

    /// <summary>The value with its low word cleared (fdlibm's __LO(x) = 0).</summary>
    public static double ClearLow(double value) => MathBlockBits64.FromBits(MathBlockBits64.ToBits(value) & 0xffff_ffff_0000_0000ul);

    /// <summary>The double whose high word and low word are given.</summary>
    public static double FromWords(int high, uint low) => MathBlockBits64.FromBits(((ulong)(uint)high << 32) | low);

    /// <summary>The canonical quiet NaN, 0x7ff8000000000000.</summary>
    public static double QuietNaN() => MathBlockBits64.FromBits(MathBlockBits64.CanonicalNaNBits);

    /// <summary>Positive infinity.</summary>
    public static double PositiveInfinity() => MathBlockBits64.FromBits(MathBlockBits64.ExponentMask);

    /// <summary>Negative infinity.</summary>
    public static double NegativeInfinity() => MathBlockBits64.FromBits(MathBlockBits64.SignMask | MathBlockBits64.ExponentMask);

    /// <summary>The correctly rounded square root (IEEE 754), by the exact soft-double routine, so every route gives the same bits; the canonical NaN for a negative value or NaN.</summary>
    public static double SquareRoot(double value) => MathBlockBits64.FromBits(MathBlockSoftDouble.Sqrt(MathBlockBits64.ToBits(value)));
}
