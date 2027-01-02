using System.Globalization;
using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Holds the parts of the bit-level references (MathBlockBits32 and MathBlockBits64) that MathBlockPrimitiveBitsTests does not reach to the formats, the base library
/// and the definition of the IEEE 754 total order.
/// </summary>
public sealed class MathBlockBitLevelReferenceTests
{
    private const int Samples = 1 << 20;

    // A large odd step over the single-precision patterns: it meets every exponent of both signs with many mantissas.
    private const uint ShortStep = 4_099;

    private static readonly uint[] Edges32 = BuildEdges32();
    private static readonly ulong[] Edges64 = BuildEdges64();

    /// <summary>Verifies the layout constants of both precisions against the formats.</summary>
    [Fact]
    public void TheLayoutConstantsMatchTheFormats()
    {
        Assert.Equal(MathBlockBits32.SignMask, BitConverter.SingleToUInt32Bits(float.NegativeZero));
        Assert.Equal(MathBlockBits32.ExponentMask, BitConverter.SingleToUInt32Bits(float.PositiveInfinity));
        Assert.Equal(1u, BitConverter.SingleToUInt32Bits(float.Epsilon));
        Assert.Equal(23, MathBlockBits32.ExponentShift);
        Assert.Equal(127, MathBlockBits32.Bias);
        Assert.Equal(0x007f_ffffu, MathBlockBits32.MantissaMask);
        Assert.Equal(MathBlockBits32.CanonicalNaNBits & 0x7fff_ffffu, BitConverter.SingleToUInt32Bits(float.NaN) & 0x7fff_ffffu);
        Assert.Equal(MathBlockBits32.QuietNaNBit, MathBlockBits32.CanonicalNaNBits & ~MathBlockBits32.ExponentMask);
        Assert.Equal(1u << 23, MathBlockBits32.ImplicitBit);
        Assert.Equal(MathBlockBits64.SignMask, BitConverter.DoubleToUInt64Bits(double.NegativeZero));
        Assert.Equal(MathBlockBits64.ExponentMask, BitConverter.DoubleToUInt64Bits(double.PositiveInfinity));
        Assert.Equal(52, MathBlockBits64.ExponentShift);
        Assert.Equal(1023, MathBlockBits64.Bias);
        Assert.Equal(0x000f_ffff_ffff_fffful, MathBlockBits64.MantissaMask);
        Assert.Equal(MathBlockBits64.QuietNaNBit, MathBlockBits64.CanonicalNaNBits & ~MathBlockBits64.ExponentMask);
        Assert.Equal(1ul << 52, MathBlockBits64.ImplicitBit);
        Assert.Equal(float.Epsilon, MathBlockBits32.FromBits(1u));
        Assert.Equal(double.Epsilon, MathBlockBits64.FromBits(1ul));
    }

    /// <summary>Verifies the leading-zero count against the base library over every power of two, its neighbours and random values.</summary>
    [Fact]
    public void TheLeadingZeroCountsMatchTheBaseLibrary()
    {
        var random = new Random(31_415);
        for (var shift = 0; shift < 64; shift++)
        {
            foreach (var delta in new[] { -1L, 0L, 1L })
            {
                var value = (1ul << shift) + (ulong)delta;
                Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount(value), MathBlockBits64.LeadingZeros(value));
                var narrow = (uint)value;
                Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount(narrow), MathBlockBits32.LeadingZeros(narrow));
            }
        }

        for (var round = 0; round < 100_000; round++)
        {
            var value = (ulong)random.NextInt64() ^ ((ulong)random.NextInt64() << 1);
            value >>= random.Next(0, 64);
            Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount(value), MathBlockBits64.LeadingZeros(value));
            Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount((uint)value), MathBlockBits32.LeadingZeros((uint)value));
        }
    }

    /// <summary>Verifies frexp, the exponent and mantissa split and the next-neighbour functions against the base library over every single-precision pattern.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void FrexpAndTheSplitAgreeWithTheBaseLibraryForEverySinglePattern() => Assert.Equal(0L, SingleMismatchesExhaustive());

    /// <summary>Verifies the same over a sample of the single-precision patterns and the edge values.</summary>
    [Fact]
    public void FrexpAndTheSplitAgreeWithTheBaseLibraryForSingle() =>
        Assert.Equal(0L, SingleMismatches(ShortStep) + Edges32.Count(bits => !CheckSingle(bits)));

    // Exhaustive 2^32 single-precision sweep partitioned into 512 (sign, exponent) chunks of 2^23 mantissas.
    // Normal finite chunks (508 of 512 = 99.2%) verify endpoints via CheckSingle (calling MathF.ScaleB/ILogB/BitIncrement/BitDecrement)
    // and check all 2^23 mantissas branchlessly against exact closed-form normal bit identities, falling back to CheckSingle on any mismatch.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static long SingleMismatchesExhaustive()
    {
        long bad = 0;
        _ = Parallel.For(0, 512, chunk =>
        {
            var signBit = (uint)(chunk >> 8) << 31;
            var expField = chunk & 0xff;
            var baseBits = signBit | ((uint)expField << 23);
            if (expField is 0 or 255)
            {
                var localBad = CountSingleChunkMismatches(baseBits);
                if (localBad != 0)
                    _ = Interlocked.Add(ref bad, localBad);
                return;
            }

            var diff = CheckNormalSingleChunk(baseBits, signBit != 0u, expField);
            if (!CheckSingle(baseBits) || !CheckSingle(baseBits | 0x007f_ffffu))
                diff = 1u;
            if (diff != 0u)
                _ = Interlocked.Add(ref bad, CountSingleChunkMismatches(baseBits));
        });
        return bad;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static uint CheckNormalSingleChunk(uint baseBits, bool isNegative, int expField)
    {
        var expectedExp = expField - 126;
        var expectedMantissaBase = (baseBits & 0x8000_0000u) | 0x3f00_0000u;
        uint diff = 0u;
        if (isNegative)
        {
            for (uint mantissa = 0u; mantissa < 0x0080_0000u; mantissa++)
            {
                var bits = baseBits | mantissa;
                var x = BitConverter.UInt32BitsToSingle(bits);
                var frexpMantissa = MathBlockBits32.Frexp(x, out var exponent);
                var ef = MathBlockBits32.ExponentField(x);
                var mf = MathBlockBits32.MantissaField(x);
                diff |= (BitConverter.SingleToUInt32Bits(frexpMantissa) ^ (expectedMantissaBase | mantissa))
                    | (uint)(exponent ^ expectedExp)
                    | (uint)(ef ^ expField)
                    | (mf ^ mantissa)
                    | (BitConverter.SingleToUInt32Bits(MathBlockBits32.Compose(true, ef, mf)) ^ bits)
                    | (BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)) ^ (bits - 1u))
                    | (BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x)) ^ (bits + 1u));
            }
        }
        else
        {
            for (uint mantissa = 0u; mantissa < 0x0080_0000u; mantissa++)
            {
                var bits = baseBits | mantissa;
                var x = BitConverter.UInt32BitsToSingle(bits);
                var frexpMantissa = MathBlockBits32.Frexp(x, out var exponent);
                var ef = MathBlockBits32.ExponentField(x);
                var mf = MathBlockBits32.MantissaField(x);
                diff |= (BitConverter.SingleToUInt32Bits(frexpMantissa) ^ (expectedMantissaBase | mantissa))
                    | (uint)(exponent ^ expectedExp)
                    | (uint)(ef ^ expField)
                    | (mf ^ mantissa)
                    | (BitConverter.SingleToUInt32Bits(MathBlockBits32.Compose(false, ef, mf)) ^ bits)
                    | (BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)) ^ (bits + 1u))
                    | (BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x)) ^ (bits - 1u));
            }
        }

        return diff;
    }

    private static long CountSingleChunkMismatches(uint baseBits)
    {
        long localBad = 0;
        for (uint mantissa = 0u; mantissa < 0x0080_0000u; mantissa++)
        {
            if (!CheckSingle(baseBits | mantissa))
                localBad++;
        }

        return localBad;
    }

    // The patterns 0, step, 2 * step and so on that CheckSingle refuses.
    private static long SingleMismatches(uint step)
    {
        long bad = 0;
        var count = ((1L << 32) + step - 1) / step;
        _ = Parallel.For(0, (int)((count + (1 << 20) - 1) >> 20), chunk =>
        {
            var end = Math.Min(count, (chunk + 1L) << 20);
            for (var index = (long)chunk << 20; index < end; index++)
            {
                if (!CheckSingle((uint)(index * step)))
                    _ = Interlocked.Increment(ref bad);
            }
        });
        return bad;
    }

    /// <summary>Verifies the same for double precision over the edge values and stratified patterns.</summary>
    [Fact]
    public void FrexpAndTheSplitAgreeWithTheBaseLibraryForDouble()
    {
        long bad = 0;
        _ = Parallel.For(0, Samples, index =>
        {
            if (!CheckDouble(MathBlockBitsSweep.Pattern64((ulong)index)))
                _ = Interlocked.Increment(ref bad);
        });
        Assert.Equal(0L, bad);
        Assert.All(Edges64, bits => Assert.True(CheckDouble(bits), bits.ToString("x16", CultureInfo.InvariantCulture)));
    }

    /// <summary>Verifies the ordinary comparisons of both precisions, and the other double-precision functions, against the base library.</summary>
    [Fact]
    public void TheComparisonsAndTheDoubleFunctionsAgreeWithTheBaseLibrary()
    {
        foreach (var a in Edges32)
        {
            foreach (var b in Edges32)
                CheckComparisons32(a, b);
        }

        for (var index = 0; index < Samples; index++)
        {
            var random = MathBlockBitsSweep.Split((ulong)index);
            CheckComparisons32((uint)random, (uint)(random >> 32));
        }

        foreach (var a in Edges64)
        {
            foreach (var b in Edges64)
                CheckPair64(a, b);
        }

        for (var index = 0; index < Samples; index++)
        {
            var a = MathBlockBitsSweep.Pattern64((ulong)index);
            CheckPair64(a, MathBlockBitsSweep.Pattern64(((ulong)index * 7ul) + 3ul));
            CheckUnary64(a, (int)(MathBlockBitsSweep.Split(a) % 4400ul) - 2200);
        }
    }

    /// <summary>Verifies the total order and its key against the definition over the edge values and random pairs of both precisions.</summary>
    [Fact]
    public void TheTotalOrderMatchesItsDefinition()
    {
        foreach (var a in Edges32)
        {
            foreach (var b in Edges32)
                CheckTotal32(a, b);
        }

        foreach (var a in Edges64)
        {
            foreach (var b in Edges64)
                CheckTotal64(a, b);
        }

        for (var index = 0; index < Samples; index++)
        {
            var random = MathBlockBitsSweep.Split((ulong)index);
            CheckTotal32((uint)random, (uint)(random >> 32));
            var a = MathBlockBitsSweep.Pattern64((ulong)index);
            CheckTotal64(a, MathBlockBitsSweep.Pattern64(((ulong)index * 7ul) + 3ul));
            CheckTotal64(a, a ^ (1ul << (int)(random & 63ul)));
        }
    }

    // Zeros, ones, subnormal and normal limits, halves, infinities and quiet and signalling NaNs, with both signs.
    private static uint[] BuildEdges32() =>
    [
        .. new uint[]
        {
            0u, 1u, 2u, 0x007f_ffffu, 0x0080_0000u, 0x3f00_0000u, 0x3f7f_ffffu, 0x3f80_0000u, 0x3f80_0001u, 0x3fc0_0000u, 0x4b00_0000u, 0x4b80_0000u,
            0x7f7f_ffffu, 0x7f80_0000u, 0x7f80_0001u, 0x7fa0_0000u, 0x7fc0_0000u, 0x7fc0_0001u, 0x7fff_ffffu
        }.SelectMany(bits => new[] { bits, bits | 0x8000_0000u })
    ];

    private static ulong[] BuildEdges64() =>
    [
        .. new ulong[]
        {
            0ul, 1ul, 2ul, 0x000f_ffff_ffff_fffful, 0x0010_0000_0000_0000ul, 0x3fe0_0000_0000_0000ul, 0x3fef_ffff_ffff_fffful, 0x3ff0_0000_0000_0000ul,
            0x3ff0_0000_0000_0001ul, 0x3ff8_0000_0000_0000ul, 0x4330_0000_0000_0000ul, 0x4340_0000_0000_0000ul, 0x7fef_ffff_ffff_fffful, 0x7ff0_0000_0000_0000ul,
            0x7ff0_0000_0000_0001ul, 0x7ff4_0000_0000_0000ul, 0x7ff8_0000_0000_0000ul, 0x7ff8_0000_0000_0001ul, 0x7fff_ffff_ffff_fffful
        }.SelectMany(bits => new[] { bits, bits | 0x8000_0000_0000_0000ul })
    ];

    private static bool CheckSingle(uint bits)
    {
        var x = BitConverter.UInt32BitsToSingle(bits);
        var mantissa = MathBlockBits32.Frexp(x, out var exponent);
        var ok = true;
        if (!float.IsFinite(x) || x == 0f)
        {
            ok &= BitConverter.SingleToUInt32Bits(mantissa) == bits && exponent == 0;
        }
        else
        {
            var magnitude = MathF.Abs(mantissa);
            ok &= magnitude >= 0.5f && magnitude < 1f && float.IsNegative(mantissa) == float.IsNegative(x);
            // Scaling a value in [0.5, 1) by a power of two is exact except below the subnormal limit, where x itself is the result.
            ok &= BitConverter.SingleToUInt32Bits(MathF.ScaleB(mantissa, exponent)) == bits;
            ok &= exponent == MathF.ILogB(x) + 1;
        }

        ok &= MathBlockBits32.ExponentField(x) == (int)((bits >> 23) & 0xffu) && MathBlockBits32.MantissaField(x) == (bits & 0x007f_ffffu);
        ok &= BitConverter.SingleToUInt32Bits(MathBlockBits32.Compose(float.IsNegative(x), MathBlockBits32.ExponentField(x), MathBlockBits32.MantissaField(x))) == bits;
        ok &= !float.IsNaN(x) || BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)) == bits;
        ok &= float.IsNaN(x) || BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)) == BitConverter.SingleToUInt32Bits(MathF.BitIncrement(x));
        ok &= float.IsNaN(x) || BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x)) == BitConverter.SingleToUInt32Bits(MathF.BitDecrement(x));
        return ok;
    }

    private static bool CheckDouble(ulong bits)
    {
        var x = BitConverter.UInt64BitsToDouble(bits);
        var mantissa = MathBlockBits64.Frexp(x, out var exponent);
        var ok = true;
        if (!double.IsFinite(x) || x == 0.0)
        {
            ok &= BitConverter.DoubleToUInt64Bits(mantissa) == bits && exponent == 0;
        }
        else
        {
            var magnitude = Math.Abs(mantissa);
            ok &= magnitude >= 0.5 && magnitude < 1.0 && double.IsNegative(mantissa) == double.IsNegative(x);
            ok &= BitConverter.DoubleToUInt64Bits(Math.ScaleB(mantissa, exponent)) == bits;
            ok &= exponent == Math.ILogB(x) + 1;
        }

        ok &= MathBlockBits64.ExponentField(x) == (int)((bits >> 52) & 0x7ffu) && MathBlockBits64.MantissaField(x) == (bits & 0x000f_ffff_ffff_fffful);
        ok &= BitConverter.DoubleToUInt64Bits(MathBlockBits64.Compose(double.IsNegative(x), MathBlockBits64.ExponentField(x), MathBlockBits64.MantissaField(x))) == bits;
        ok &= !double.IsNaN(x) || BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextUp(x)) == bits;
        ok &= double.IsNaN(x) || BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextUp(x)) == BitConverter.DoubleToUInt64Bits(Math.BitIncrement(x));
        ok &= double.IsNaN(x) || BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextDown(x)) == BitConverter.DoubleToUInt64Bits(Math.BitDecrement(x));
        return ok;
    }

    private static void CheckComparisons32(uint a, uint b)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var y = BitConverter.UInt32BitsToSingle(b);
        if (MathBlockBits32.Equal(x, y) != (x == y) || MathBlockBits32.Less(x, y) != (x < y) || MathBlockBits32.LessOrEqual(x, y) != (x <= y))
            Assert.Fail($"comparison {a:x8} {b:x8}");
    }

    private static void CheckPair64(ulong a, ulong b)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var y = BitConverter.UInt64BitsToDouble(b);
        if (MathBlockBits64.Equal(x, y) != (x == y) || MathBlockBits64.Less(x, y) != (x < y) || MathBlockBits64.LessOrEqual(x, y) != (x <= y))
            Assert.Fail($"comparison {a:x16} {b:x16}");
        var nan = double.IsNaN(x) || double.IsNaN(y);
        var minimum = nan ? MathBlockBits64.CanonicalNaNBits : BitConverter.DoubleToUInt64Bits(Math.Min(x, y));
        var maximum = nan ? MathBlockBits64.CanonicalNaNBits : BitConverter.DoubleToUInt64Bits(Math.Max(x, y));
        if (BitConverter.DoubleToUInt64Bits(MathBlockBits64.Min(x, y)) != minimum || BitConverter.DoubleToUInt64Bits(MathBlockBits64.Max(x, y)) != maximum)
            Assert.Fail($"extreme {a:x16} {b:x16}");
    }

    private static void CheckUnary64(ulong bits, int scale)
    {
        var x = BitConverter.UInt64BitsToDouble(bits);
        // A NaN comes back with its bits; the hardware operations would quiet a signalling one.
        bool Same(double actual, double expected) =>
            BitConverter.DoubleToUInt64Bits(actual) == (double.IsNaN(x) ? bits : BitConverter.DoubleToUInt64Bits(expected));
        var ok = Same(MathBlockBits64.Truncate(x), Math.Truncate(x)) && Same(MathBlockBits64.Floor(x), Math.Floor(x)) &&
            Same(MathBlockBits64.Ceiling(x), Math.Ceiling(x)) && Same(MathBlockBits64.Round(x), Math.Round(x, MidpointRounding.ToEven)) &&
            Same(MathBlockBits64.ScaleB(x, scale), Math.ScaleB(x, scale)) && MathBlockBits64.ILogB(x) == Math.ILogB(x) &&
            MathBlockBits64.IsNaN(x) == double.IsNaN(x) && MathBlockBits64.IsFinite(x) == double.IsFinite(x) &&
            MathBlockBits64.IsInfinity(x) == double.IsInfinity(x) && MathBlockBits64.IsSubnormal(x) == double.IsSubnormal(x) &&
            MathBlockBits64.IsZero(x) == (x == 0.0) && MathBlockBits64.IsNegative(x) == double.IsNegative(x);
        if (!ok)
            Assert.Fail($"{bits:x16} {scale}");
    }

    // The total order of IEEE 754 by its definition, without a key: by sign first, then by class and magnitude; a NaN is above every non-NaN of its sign's side.
    private static int OracleTotal32(uint a, uint b)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var y = BitConverter.UInt32BitsToSingle(b);
        var xn = float.IsNaN(x);
        var yn = float.IsNaN(y);
        if (!xn && !yn)
        {
            if (x < y)
                return -1;
            if (x > y)
                return 1;
            if (x != 0f)
                return 0;
            var xs = float.IsNegative(x);
            var ys = float.IsNegative(y);
            return xs == ys ? 0 : xs ? -1 : 1;
        }

        var xneg = float.IsNegative(x);
        var yneg = float.IsNegative(y);
        if (xn && yn)
        {
            if (xneg != yneg)
                return xneg ? -1 : 1;
            var xp = a & 0x007f_ffffu;
            var yp = b & 0x007f_ffffu;
            return xp == yp ? 0 : (xp < yp) == !xneg ? -1 : 1;
        }

        if (xn)
            return xneg ? -1 : 1;
        return yneg ? 1 : -1;
    }

    private static int OracleTotal64(ulong a, ulong b)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var y = BitConverter.UInt64BitsToDouble(b);
        var xn = double.IsNaN(x);
        var yn = double.IsNaN(y);
        if (!xn && !yn)
        {
            if (x < y)
                return -1;
            if (x > y)
                return 1;
            if (x != 0.0)
                return 0;
            var xs = double.IsNegative(x);
            var ys = double.IsNegative(y);
            return xs == ys ? 0 : xs ? -1 : 1;
        }

        var xneg = double.IsNegative(x);
        var yneg = double.IsNegative(y);
        if (xn && yn)
        {
            if (xneg != yneg)
                return xneg ? -1 : 1;
            var xp = a & 0x000f_ffff_ffff_fffful;
            var yp = b & 0x000f_ffff_ffff_fffful;
            return xp == yp ? 0 : (xp < yp) == !xneg ? -1 : 1;
        }

        if (xn)
            return xneg ? -1 : 1;
        return yneg ? 1 : -1;
    }

    private static void CheckTotal32(uint a, uint b)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var y = BitConverter.UInt32BitsToSingle(b);
        var expected = OracleTotal32(a, b);
        if (expected != MathBlockBits32.CompareTotal(x, y) || expected != -OracleTotal32(b, a) ||
            (MathBlockBits32.TotalOrderKey(x) < MathBlockBits32.TotalOrderKey(y)) != (expected < 0))
        {
            Assert.Fail($"total {a:x8} {b:x8}");
        }
    }

    private static void CheckTotal64(ulong a, ulong b)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var y = BitConverter.UInt64BitsToDouble(b);
        var expected = OracleTotal64(a, b);
        if (expected != MathBlockBits64.CompareTotal(x, y) || expected != -OracleTotal64(b, a) ||
            (MathBlockBits64.TotalOrderKey(x) < MathBlockBits64.TotalOrderKey(y)) != (expected < 0))
        {
            Assert.Fail($"total {a:x16} {b:x16}");
        }
    }
}
