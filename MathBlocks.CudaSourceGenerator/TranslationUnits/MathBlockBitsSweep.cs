#pragma warning disable CS0078, CS0649

using Supprocom.MathBlocks;

// The functions, patterns and checksum of the device parity sweep of the single-precision bit-level primitives, and the patterns of the tests' samples.
// This file has no CSharp2CUDA type: the tests compile it for CoreCLR and the translation of MathBlockBitsDevice.cs reaches it, so the host and a
// device evaluate the same operands and fold the same results.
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

    // The second operand of a binary function and the exponent of a scaling, derived from the first operand.
    public static uint Second32(uint operand) => (operand * 0x85eb_ca6bu) ^ (operand >> 15);

    public static int ScaleExponent32(uint operand) => (int)((operand * 0x2545_f491u) >> 22) - 512;

    // The index-th operand of a double-precision sample. Eight classes in turn: any pattern; exponents -32 to 31; exponents 48 to 55, which reach 2^52 and 2^53;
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

    // The functions of MathBlockBits32 by number, as the kernels of MathBlockBitsDevice take them.
    public const int FunctionCount = 12;

    // The result bits of one function on one operand. The second operand of a binary function and the exponent of the scaling come from the first.
    // The last function folds every other one.
    public static uint Evaluate32(int function, uint operand)
    {
        var x = MathBlockBits32.FromBits(operand);
        var z = MathBlockBits32.FromBits(Second32(operand));
        switch (function)
        {
            case 0: return MathBlockBits32.ToBits(MathBlockBits32.Abs(x));
            case 1: return MathBlockBits32.ToBits(MathBlockBits32.Negate(x));
            case 2: return MathBlockBits32.ToBits(MathBlockBits32.Truncate(x));
            case 3: return MathBlockBits32.ToBits(MathBlockBits32.Floor(x));
            case 4: return MathBlockBits32.ToBits(MathBlockBits32.Ceiling(x));
            case 5: return MathBlockBits32.ToBits(MathBlockBits32.Round(x));
            case 6: return MathBlockBits32.ToBits(MathBlockBits32.CopySign(x, z));
            case 7: return MathBlockBits32.ToBits(MathBlockBits32.Min(x, z));
            case 8: return MathBlockBits32.ToBits(MathBlockBits32.Max(x, z));
            case 9: return (uint)MathBlockBits32.ILogB(x);
            case 10: return MathBlockBits32.ToBits(MathBlockBits32.ScaleB(x, ScaleExponent32(operand)));
            default: return Fold32(operand);
        }
    }

    // Every other function of MathBlockBits32, folded into one word: the flags, the comparisons with a second operand, the neighbours,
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
}
