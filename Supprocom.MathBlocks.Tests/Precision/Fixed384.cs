using System.Numerics;
using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Stack-allocated 640-bit signed magnitude integer (ten 64-bit limbs: six fraction limbs = 384 fraction bits, four integer limbs = 256 integer bits)
/// matching <see cref="HighPrecisionReference"/>'s 384-bit <see cref="BigInteger"/> fixed-point arithmetic bit for bit without heap allocations.
/// </summary>
internal unsafe struct Fixed384
{
    public const int LimbCount = 10;
    public const int FractionLimbs = 6;
    public const int FractionBits = 384;

    public bool Negative;
    public fixed ulong Limbs[LimbCount];

    public static Fixed384 Zero => default;

    public static Fixed384 One
    {
        get
        {
            var value = default(Fixed384);
            value.Limbs[FractionLimbs] = 1ul;
            return value;
        }
    }

    public readonly bool IsZero
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => (Limbs[0] | Limbs[1] | Limbs[2] | Limbs[3] | Limbs[4] | Limbs[5] | Limbs[6] | Limbs[7] | Limbs[8] | Limbs[9]) == 0ul;
    }

    public static Fixed384 FromBigInteger(BigInteger value)
    {
        if (value.IsZero)
            return default;
        var result = default(Fixed384);
        var negative = value.Sign < 0;
        var magnitude = negative ? -value : value;
        Span<byte> bytes = stackalloc byte[LimbCount * sizeof(ulong) + 1];
        if (!magnitude.TryWriteBytes(bytes, out var written, isUnsigned: true, isBigEndian: false) || written > LimbCount * sizeof(ulong))
            throw new OverflowException("Value exceeds Fixed384 capacity.");
        for (var i = 0; i < written; i++)
            result.Limbs[i >> 3] |= (ulong)bytes[i] << ((i & 7) << 3);
        result.Negative = negative && !result.IsZero;
        return result;
    }

    public readonly BigInteger ToBigInteger()
    {
        if (IsZero)
            return BigInteger.Zero;
        Span<byte> bytes = stackalloc byte[LimbCount * sizeof(ulong)];
        for (var limb = 0; limb < LimbCount; limb++)
        {
            var word = Limbs[limb];
            var baseOffset = limb << 3;
            for (var b = 0; b < 8; b++)
                bytes[baseOffset + b] = (byte)(word >> (b << 3));
        }

        var magnitude = new BigInteger(bytes, isUnsigned: true, isBigEndian: false);
        return Negative ? -magnitude : magnitude;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public readonly Fixed384 Negate()
    {
        if (IsZero)
            return default;
        var copy = this;
        copy.Negative = !Negative;
        return copy;
    }

    public static Fixed384 Add(in Fixed384 a, in Fixed384 b)
    {
        if (a.IsZero)
            return b;
        if (b.IsZero)
            return a;
        if (a.Negative == b.Negative)
        {
            var sum = AddMagnitudes(in a, in b);
            sum.Negative = a.Negative;
            return sum;
        }

        var cmp = CompareMagnitudes(in a, in b);
        if (cmp == 0)
            return default;
        if (cmp > 0)
        {
            var diff = SubtractMagnitudes(in a, in b);
            diff.Negative = a.Negative;
            return diff;
        }
        else
        {
            var diff = SubtractMagnitudes(in b, in a);
            diff.Negative = b.Negative;
            return diff;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static Fixed384 Subtract(in Fixed384 a, in Fixed384 b) => Add(in a, b.Negate());

    /// <summary>Exact truncation-toward-zero fixed-point product: sign(a*b) * ((|a| * |b|) &gt;&gt; 384).</summary>
    public static Fixed384 Multiply(in Fixed384 a, in Fixed384 b)
    {
        if (a.IsZero || b.IsZero)
            return default;
        Span<ulong> product = stackalloc ulong[LimbCount * 2];
        for (var i = 0; i < LimbCount; i++)
        {
            var ai = a.Limbs[i];
            if (ai == 0ul)
                continue;
            ulong carry = 0ul;
            for (var j = 0; j < LimbCount; j++)
            {
                var high = Math.BigMul(ai, b.Limbs[j], out var low);
                var sum1 = product[i + j] + low;
                var c1 = sum1 < low ? 1ul : 0ul;
                var sum2 = sum1 + carry;
                var c2 = sum2 < carry ? 1ul : 0ul;
                product[i + j] = sum2;
                carry = high + c1 + c2;
            }
            product[i + LimbCount] = carry;
        }

        var result = default(Fixed384);
        ulong nonZero = 0ul;
        for (var k = 0; k < LimbCount; k++)
        {
            var word = product[k + FractionLimbs];
            result.Limbs[k] = word;
            nonZero |= word;
        }

        result.Negative = nonZero != 0ul && (a.Negative ^ b.Negative);
        return result;
    }

    /// <summary>Exact truncation-toward-zero integer division by a 32-bit signed divisor.</summary>
    public static Fixed384 Divide(in Fixed384 a, int divisor)
    {
        if (a.IsZero)
            return default;
        var negativeDivisor = divisor < 0;
        var d = (ulong)(negativeDivisor ? -(long)divisor : divisor);
        var result = default(Fixed384);
        UInt128 remainder = 0;
        ulong nonZero = 0ul;
        for (var i = LimbCount - 1; i >= 0; i--)
        {
            var dividend = (remainder << 64) | a.Limbs[i];
            var q = (ulong)(dividend / d);
            remainder = dividend % d;
            result.Limbs[i] = q;
            nonZero |= q;
        }

        result.Negative = nonZero != 0ul && (a.Negative ^ negativeDivisor);
        return result;
    }

    /// <summary>Exact truncation-toward-zero right shift by <paramref name="bits"/> (&gt;= 0, &lt; 64): sign(a) * (|a| &gt;&gt; bits).</summary>
    public readonly Fixed384 ShiftRightSmall(int bits)
    {
        if (bits == 0 || IsZero)
            return this;
        var result = default(Fixed384);
        ulong nonZero = 0ul;
        for (var i = 0; i < LimbCount - 1; i++)
        {
            var word = (Limbs[i] >> bits) | (Limbs[i + 1] << (64 - bits));
            result.Limbs[i] = word;
            nonZero |= word;
        }
        var top = Limbs[LimbCount - 1] >> bits;
        result.Limbs[LimbCount - 1] = top;
        nonZero |= top;
        result.Negative = nonZero != 0ul && Negative;
        return result;
    }

    /// <summary>Exact left shift by <paramref name="bits"/> (&gt;= 0, &lt; 64).</summary>
    public readonly Fixed384 ShiftLeftSmall(int bits)
    {
        if (bits == 0 || IsZero)
            return this;
        var result = default(Fixed384);
        result.Limbs[0] = Limbs[0] << bits;
        for (var i = 1; i < LimbCount; i++)
            result.Limbs[i] = (Limbs[i] << bits) | (Limbs[i - 1] >> (64 - bits));
        result.Negative = Negative;
        return result;
    }

    private static int CompareMagnitudes(in Fixed384 a, in Fixed384 b)
    {
        for (var i = LimbCount - 1; i >= 0; i--)
        {
            if (a.Limbs[i] != b.Limbs[i])
                return a.Limbs[i] > b.Limbs[i] ? 1 : -1;
        }
        return 0;
    }

    private static Fixed384 AddMagnitudes(in Fixed384 a, in Fixed384 b)
    {
        var result = default(Fixed384);
        ulong carry = 0ul;
        for (var i = 0; i < LimbCount; i++)
        {
            var ai = a.Limbs[i];
            var bi = b.Limbs[i];
            var s1 = ai + bi;
            var c1 = s1 < ai ? 1ul : 0ul;
            var s2 = s1 + carry;
            var c2 = s2 < carry ? 1ul : 0ul;
            result.Limbs[i] = s2;
            carry = c1 + c2;
        }
        return result;
    }

    private static Fixed384 SubtractMagnitudes(in Fixed384 larger, in Fixed384 smaller)
    {
        var result = default(Fixed384);
        ulong borrow = 0ul;
        for (var i = 0; i < LimbCount; i++)
        {
            var li = larger.Limbs[i];
            var si = smaller.Limbs[i];
            var d1 = li - si;
            var b1 = li < si ? 1ul : 0ul;
            var d2 = d1 - borrow;
            var b2 = d1 < borrow ? 1ul : 0ul;
            result.Limbs[i] = d2;
            borrow = b1 + b2;
        }
        return result;
    }
}
