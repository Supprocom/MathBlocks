#pragma warning disable CS0078, CS0649

using Supprocom.MathBlocks;

// The patterns and the checksum of the device parity and speed sweeps of the bit-level primitives. This file has no CSharp2CUDA type: the
// tests compile it for CoreCLR and the generator's translation of MathBlockBitsDevice.cs reaches it, so the host and a device generate the same
// operands and fold the same results.
internal static class MathBlockBitsSweep
{
    private const ulong Golden = 0x9e37_79b9_7f4a_7c15ul;

    public static ulong Split(ulong state)
    {
        var value = state + Golden;
        value = (value ^ (value >> 30)) * 0xbf58_476d_1ce4_e5b9ul;
        value = (value ^ (value >> 27)) * 0x94d0_49bb_1331_11ebul;
        return value ^ (value >> 31);
    }

    // The checksum of one (operand, result) pair; a sweep adds the values, so the order of the pairs does not matter.
    public static ulong Mix32(uint operand, uint result)
    {
        var value = (((ulong)operand << 32) | result) * Golden;
        return value ^ (value >> 29);
    }

    public static ulong Mix64(ulong operand, ulong result)
    {
        var value = (operand * Golden) ^ (result * 0xc2b2_ae3d_27d4_eb4ful);
        value ^= value >> 29;
        return value * Golden;
    }

    // The second operand of a binary function and the exponent of a scaling, derived from the first operand.
    public static uint Second32(uint operand) => (operand * 0x85eb_ca6bu) ^ (operand >> 15);

    public static int ScaleExponent32(uint operand) => (int)((operand * 0x2545_f491u) >> 22) - 512;

    public static ulong Second64(ulong operand) => Split(operand ^ 0x1234_5678_9abc_def1ul);

    public static int ScaleExponent64(ulong operand) => (int)((Split(operand) >> 40) % 4400ul) - 2200;

    // The index-th operand of the double sweep. Eight classes in turn: any pattern; exponents -32 to 31; exponents 48 to 55, which reach 2^52 and 2^53;
    // subnormals; zeros, infinities and NaNs; k + 0.5; integers; and the neighbours of the integers.
    public static ulong Pattern64(ulong index)
    {
        var random = Split(index);
        var sign = random & 0x8000_0000_0000_0000ul;
        var mantissa = (random >> 11) & 0x000f_ffff_ffff_fffful;
        switch (index & 7ul)
        {
            case 0ul:
                return random;
            case 1ul:
                return sign | ((1023ul - 32ul + ((random >> 3) & 63ul)) << 52) | mantissa;
            case 2ul:
                return sign | ((1023ul + 48ul + ((random >> 3) & 7ul)) << 52) | mantissa;
            case 3ul:
                return sign | mantissa;
            case 4ul:
                {
                    var kind = (random >> 3) & 7ul;
                    if (kind == 0ul)
                        return sign;
                    if (kind == 1ul)
                        return sign | 0x7ff0_0000_0000_0000ul;
                    return sign | 0x7ff0_0000_0000_0000ul | (mantissa >> (int)((random >> 6) & 31ul)) | (kind == 2ul ? 0x0008_0000_0000_0000ul : 0ul) | 1ul;
                }

            case 5ul:
                {
                    var integral = (long)(random >> (int)(12ul + ((random >> 3) & 31ul)));
                    var magnitude = (double)integral + 0.5;
                    return (ulong)System.BitConverter.DoubleToInt64Bits(sign != 0ul ? -magnitude : magnitude);
                }

            case 6ul:
                {
                    var integral = (long)(random >> (int)(12ul + ((random >> 3) & 31ul)));
                    var magnitude = (double)integral;
                    return (ulong)System.BitConverter.DoubleToInt64Bits(sign != 0ul ? -magnitude : magnitude);
                }

            default:
                {
                    var integral = (long)(random >> (int)(12ul + ((random >> 3) & 31ul)));
                    var value = (double)integral;
                    var bits = (ulong)System.BitConverter.DoubleToInt64Bits(value);
                    bits += (random >> 3) & 1ul;
                    bits -= ((random >> 4) & 1ul) != 0ul && bits > 0ul ? 1ul : 0ul;
                    return sign | (bits & 0x7fff_ffff_ffff_fffful);
                }
        }
    }

    // Every function of MathBlockBits32 that has no hardware candidate, folded into one word: the flags, the comparisons with a second operand, the neighbours,
    // the split into mantissa and exponent, and the leading-zero count.
    public static uint Fold32(uint operand)
    {
        var x = MathBlockBits32.FromBits(operand);
        var z = MathBlockBits32.FromBits(Second32(operand));
        int exponent;
        var m = MathBlockBits32.Frexp(x, out exponent);
        uint flags = (MathBlockBits32.IsNegative(x) ? 1u : 0u) | (MathBlockBits32.IsNaN(x) ? 2u : 0u) | (MathBlockBits32.IsInfinity(x) ? 4u : 0u) | (MathBlockBits32.IsFinite(x) ? 8u : 0u) |
            (MathBlockBits32.IsZero(x) ? 16u : 0u) | (MathBlockBits32.IsSubnormal(x) ? 32u : 0u) | (MathBlockBits32.Equal(x, z) ? 64u : 0u) | (MathBlockBits32.Less(x, z) ? 128u : 0u) |
            (MathBlockBits32.LessOrEqual(x, z) ? 256u : 0u);
        uint word = MathBlockBits32.ToBits(m) ^ MathBlockBits32.ToBits(MathBlockBits32.NextUp(x)) ^ (MathBlockBits32.ToBits(MathBlockBits32.NextDown(x)) * 3u) ^ (uint)exponent ^ (uint)MathBlockBits32.Sign(x) ^
            (uint)MathBlockBits32.CompareTotal(x, z) ^ (uint)MathBlockBits32.ExponentField(x) ^ MathBlockBits32.MantissaField(x) ^
            MathBlockBits32.ToBits(MathBlockBits32.Compose(MathBlockBits32.IsNegative(x), MathBlockBits32.ExponentField(x), MathBlockBits32.MantissaField(x)));
        uint total = (uint)MathBlockBits32.TotalOrderKey(x) ^ (uint)MathBlockBits32.LeadingZeros(operand);
        return flags ^ word ^ total;
    }

    // Every function of MathBlockBits64 that has no hardware candidate, folded into one word: the flags, the comparisons with a second operand, the neighbours,
    // the split into mantissa and exponent, and the leading-zero count.
    public static ulong Fold64(ulong operand)
    {
        var x = MathBlockBits64.FromBits(operand);
        var z = MathBlockBits64.FromBits(Second64(operand));
        int exponent;
        var m = MathBlockBits64.Frexp(x, out exponent);
        ulong flags = (MathBlockBits64.IsNegative(x) ? 1u : 0u) | (MathBlockBits64.IsNaN(x) ? 2u : 0u) | (MathBlockBits64.IsInfinity(x) ? 4u : 0u) | (MathBlockBits64.IsFinite(x) ? 8u : 0u) |
            (MathBlockBits64.IsZero(x) ? 16u : 0u) | (MathBlockBits64.IsSubnormal(x) ? 32u : 0u) | (MathBlockBits64.Equal(x, z) ? 64u : 0u) | (MathBlockBits64.Less(x, z) ? 128u : 0u) |
            (MathBlockBits64.LessOrEqual(x, z) ? 256u : 0u);
        ulong word = MathBlockBits64.ToBits(m) ^ MathBlockBits64.ToBits(MathBlockBits64.NextUp(x)) ^ (MathBlockBits64.ToBits(MathBlockBits64.NextDown(x)) * 3u) ^ (ulong)exponent ^ (ulong)MathBlockBits64.Sign(x) ^
            (ulong)MathBlockBits64.CompareTotal(x, z) ^ (ulong)MathBlockBits64.ExponentField(x) ^ MathBlockBits64.MantissaField(x) ^
            MathBlockBits64.ToBits(MathBlockBits64.Compose(MathBlockBits64.IsNegative(x), MathBlockBits64.ExponentField(x), MathBlockBits64.MantissaField(x)));
        ulong total = (ulong)MathBlockBits64.TotalOrderKey(x) ^ (ulong)MathBlockBits64.LeadingZeros(operand);
        return flags ^ word ^ total;
    }
}
