#pragma warning disable RCS1242 // Fixed384 is an 88-byte struct with a fixed limb buffer; pass by read-only ref to avoid copies
using System.Numerics;
using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Stack-allocated 640-bit signed magnitude integer (ten 64-bit limbs: six fraction limbs = 384 fraction bits, four integer limbs = 256 integer bits)
/// matching <see cref="HighPrecisionReference"/>'s 384-bit fixed-point arithmetic without heap allocations.
/// </summary>
[SkipLocalsInit]
internal unsafe struct Fixed384
{
    public const int LimbCount = 10;
    public const int FractionLimbs = 6;
    public const int FractionBits = 384;

    public int Top;
    public bool Negative;
    public fixed ulong Limbs[LimbCount];

    private struct Product20
    {
        public fixed ulong Words[LimbCount * 2];
    }

    public static Fixed384 Zero => default;

    public static Fixed384 One
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get
        {
            var value = default(Fixed384);
            value.Limbs[FractionLimbs] = 1ul;
            value.Top = FractionLimbs + 1;
            return value;
        }
    }

    public static Fixed384 Two
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get
        {
            var value = default(Fixed384);
            value.Limbs[FractionLimbs] = 2ul;
            value.Top = FractionLimbs + 1;
            return value;
        }
    }

    public static Fixed384 Three
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get
        {
            var value = default(Fixed384);
            value.Limbs[FractionLimbs] = 3ul;
            value.Top = FractionLimbs + 1;
            return value;
        }
    }

    public readonly bool IsZero
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        get => Top == 0;
    }

    /// <summary>Exact conversion of any finite double with |x| &lt; 2^255 into 384-bit fixed point (truncating toward zero below 2^-384).</summary>
    public static void FromDouble(double value, out Fixed384 result)
    {
        result = default;
        var bits = (ulong)BitConverter.DoubleToInt64Bits(value);
        var magBits = bits & 0x7fff_ffff_ffff_fffful;
        if (magBits == 0ul)
            return;

        var field = (int)(magBits >> 52);
        var frac = magBits & 0x000f_ffff_ffff_fffful;
        var mant = field == 0 ? frac : (1ul << 52) | frac;
        var exp = (field == 0 ? -1074 : field - 1075) + FractionBits;
        if (exp <= -64)
            return;

        if (exp < 0)
        {
            var shifted = mant >> (-exp);
            if (shifted == 0ul)
                return;
            result.Limbs[0] = shifted;
            result.Top = 1;
            result.Negative = (bits >> 63) != 0ul;
            return;
        }

        var wordIndex = exp >> 6;
        var bitShift = exp & 63;
        if (wordIndex >= LimbCount)
            throw new OverflowException("Double exceeds Fixed384 range.");

        var low = mant << bitShift;
        result.Limbs[wordIndex] = low;
        var top = low != 0ul ? wordIndex + 1 : 0;
        if (bitShift > 0 && wordIndex + 1 < LimbCount)
        {
            var high = mant >> (64 - bitShift);
            if (high != 0ul)
            {
                result.Limbs[wordIndex + 1] = high;
                top = wordIndex + 2;
            }
        }

        result.Top = top;
        result.Negative = top > 0 && (bits >> 63) != 0ul;
    }

    public static Fixed384 FromDouble(double value)
    {
        FromDouble(value, out var r);
        return r;
    }

    public readonly double ToDouble()
    {
        if (Top == 0)
            return 0d;
        var hiIndex = Top - 1;
        var hi = Limbs[hiIndex];
        var v = Math.ScaleB((double)hi, (hiIndex - FractionLimbs) * 64);
        if (hiIndex > 0)
            v += Math.ScaleB((double)Limbs[hiIndex - 1], (hiIndex - 1 - FractionLimbs) * 64);
        return Negative ? -v : v;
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
        var top = (written + 7) >> 3;
        while (top > 0 && result.Limbs[top - 1] == 0ul)
            top--;
        result.Top = top;
        result.Negative = negative && top > 0;
        return result;
    }

    public readonly BigInteger ToBigInteger()
    {
        if (Top == 0)
            return BigInteger.Zero;
        var byteLen = Top * sizeof(ulong);
        Span<byte> bytes = stackalloc byte[byteLen];
        for (var limb = 0; limb < Top; limb++)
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
        if (Top == 0)
            return default;
        var copy = this;
        copy.Negative = !Negative;
        return copy;
    }

    public static void Add(in Fixed384 a, in Fixed384 b, out Fixed384 result)
    {
        if (a.Top == 0)
        {
            result = b;
            return;
        }
        if (b.Top == 0)
        {
            result = a;
            return;
        }
        if (a.Negative == b.Negative)
        {
            AddMagnitudes(in a, in b, out result);
            result.Negative = a.Negative;
            return;
        }

        var cmp = CompareMagnitudes(in a, in b);
        if (cmp == 0)
        {
            result = default;
            return;
        }
        if (cmp > 0)
        {
            SubtractMagnitudes(in a, in b, out result);
            result.Negative = a.Negative;
        }
        else
        {
            SubtractMagnitudes(in b, in a, out result);
            result.Negative = b.Negative;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static Fixed384 Add(in Fixed384 a, in Fixed384 b)
    {
        Add(in a, in b, out var r);
        return r;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static void AddInPlace(ref Fixed384 acc, in Fixed384 term)
    {
        Add(in acc, in term, out var next);
        acc = next;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static void Subtract(in Fixed384 a, in Fixed384 b, out Fixed384 result)
    {
        var negB = b.Negate();
        Add(in a, in negB, out result);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static Fixed384 Subtract(in Fixed384 a, in Fixed384 b)
    {
        Subtract(in a, in b, out var r);
        return r;
    }

    public static void Multiply(in Fixed384 a, in Fixed384 b, out Fixed384 result)
    {
        int aTop = a.Top;
        int bTop = b.Top;
        if (aTop == 0 || bTop == 0 || aTop + bTop <= FractionLimbs)
        {
            result = default;
            return;
        }

        Product20 product = default;
        var maxOut = aTop + bTop;
        for (var i = 0; i < aTop; i++)
        {
            var ai = a.Limbs[i];
            if (ai == 0ul)
                continue;
            ulong carry = 0ul;
            for (var j = 0; j < bTop; j++)
            {
                var high = Math.BigMul(ai, b.Limbs[j], out var low);
                var idx = i + j;
                var sum1 = product.Words[idx] + low;
                var c1 = sum1 < low ? 1ul : 0ul;
                var sum2 = sum1 + carry;
                var c2 = sum2 < carry ? 1ul : 0ul;
                product.Words[idx] = sum2;
                carry = high + c1 + c2;
            }
            product.Words[i + bTop] = carry;
        }

        result = default;
        var resLimit = Math.Min(LimbCount, maxOut - FractionLimbs);
        var top = 0;
        for (var k = 0; k < resLimit; k++)
        {
            var word = product.Words[k + FractionLimbs];
            result.Limbs[k] = word;
            if (word != 0ul)
                top = k + 1;
        }

        result.Top = top;
        result.Negative = top > 0 && (a.Negative ^ b.Negative);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static Fixed384 Multiply(in Fixed384 a, in Fixed384 b)
    {
        Multiply(in a, in b, out var r);
        return r;
    }

    /// <summary>Exact integer product: a * factor (where factor is a signed 32-bit integer).</summary>
    public static void MultiplyInt(in Fixed384 a, int factor, out Fixed384 result)
    {
        if (a.Top == 0 || factor == 0)
        {
            result = default;
            return;
        }

        var negFactor = factor < 0;
        var m = (ulong)(negFactor ? -(long)factor : factor);
        result = default;
        ulong carry = 0ul;
        var top = 0;
        for (var i = 0; i < a.Top; i++)
        {
            var high = Math.BigMul(a.Limbs[i], m, out var low);
            var sum = low + carry;
            var c = sum < low ? 1ul : 0ul;
            result.Limbs[i] = sum;
            if (sum != 0ul)
                top = i + 1;
            carry = high + c;
        }
        if (carry != 0ul && a.Top < LimbCount)
        {
            result.Limbs[a.Top] = carry;
            top = a.Top + 1;
        }
        result.Top = top;
        result.Negative = top > 0 && (a.Negative ^ negFactor);
    }

    public static void Divide(in Fixed384 a, int divisor, out Fixed384 result)
    {
        int aTop = a.Top;
        if (aTop == 0)
        {
            result = default;
            return;
        }

        var negativeDivisor = divisor < 0;
        var d = (ulong)(negativeDivisor ? -(long)divisor : divisor);
        result = default;
        ulong rem = 0ul;
        var top = 0;
        for (var i = aTop - 1; i >= 0; i--)
        {
            var word = a.Limbs[i];
            ulong q;
            if (rem == 0ul)
            {
                q = word / d;
                rem = word - (q * d);
            }
            else
            {
                var d1 = (rem << 32) | (word >> 32);
                var q1 = d1 / d;
                rem = d1 - (q1 * d);
                var d0 = (rem << 32) | (uint)word;
                var q0 = d0 / d;
                rem = d0 - (q0 * d);
                q = (q1 << 32) | q0;
            }

            result.Limbs[i] = q;
            if (top == 0 && q != 0ul)
                top = i + 1;
        }

        result.Top = top;
        result.Negative = top > 0 && (a.Negative ^ negativeDivisor);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static Fixed384 Divide(in Fixed384 a, int divisor)
    {
        Divide(in a, divisor, out var r);
        return r;
    }

    /// <summary>384-bit reciprocal 1 / b via 3 Newton-Raphson iterations from double seed (52 -> 104 -> 208 -> 416 bits), for |b| in [2^-100, 2^100].</summary>
    public static void Reciprocal(in Fixed384 b, out Fixed384 inv)
    {
        FromDouble(1.0 / b.ToDouble(), out var r);
        var two = Two;
        for (var step = 0; step < 3; step++)
        {
            Multiply(in b, in r, out var br);
            Subtract(in two, in br, out var factor);
            Multiply(in r, in factor, out var next);
            r = next;
        }
        inv = r;
    }

    /// <summary>384-bit fixed-point quotient num / den for |den| in [2^-100, 2^100].</summary>
    public static void DivideFixed(in Fixed384 num, in Fixed384 den, out Fixed384 quot)
    {
        if (num.Top == 0)
        {
            quot = default;
            return;
        }
        Reciprocal(in den, out var inv);
        Multiply(in num, in inv, out quot);
    }

    /// <summary>384-bit square root for a in [2^-80, 2^80] via 3 division-free coupled Newton iterations for 1/sqrt(a).</summary>
    public static void Sqrt(in Fixed384 a, out Fixed384 root)
    {
        if (a.Top == 0)
        {
            root = default;
            return;
        }

        FromDouble(1.0 / Math.Sqrt(a.ToDouble()), out var r);
        var three = Three;
        for (var step = 0; step < 3; step++)
        {
            Multiply(in r, in r, out var r2);
            Multiply(in a, in r2, out var ar2);
            Subtract(in three, in ar2, out var diff);
            Multiply(in r, in diff, out var prod);
            r = prod.ShiftRightSmall(1);
        }

        Multiply(in a, in r, out root);
    }

    public readonly Fixed384 ShiftRightSmall(int bits)
    {
        if (bits == 0 || Top == 0)
            return this;
        var result = default(Fixed384);
        var top = 0;
        for (var i = 0; i < Top - 1; i++)
        {
            var word = (Limbs[i] >> bits) | (Limbs[i + 1] << (64 - bits));
            result.Limbs[i] = word;
            if (word != 0ul)
                top = i + 1;
        }
        var last = Limbs[Top - 1] >> bits;
        result.Limbs[Top - 1] = last;
        if (last != 0ul)
            top = Top;
        result.Top = top;
        result.Negative = top > 0 && Negative;
        return result;
    }

    public readonly Fixed384 ShiftLeftSmall(int bits)
    {
        if (bits == 0 || Top == 0)
            return this;
        var result = default(Fixed384);
        var top = 0;
        var first = Limbs[0] << bits;
        result.Limbs[0] = first;
        if (first != 0ul)
            top = 1;
        var limit = Math.Min(LimbCount, Top + 1);
        for (var i = 1; i < limit; i++)
        {
            var current = i < Top ? Limbs[i] : 0ul;
            var word = (current << bits) | (Limbs[i - 1] >> (64 - bits));
            result.Limbs[i] = word;
            if (word != 0ul)
                top = i + 1;
        }
        result.Top = top;
        result.Negative = top > 0 && Negative;
        return result;
    }

    private static int CompareMagnitudes(in Fixed384 a, in Fixed384 b)
    {
        if (a.Top != b.Top)
            return a.Top > b.Top ? 1 : -1;
        for (var i = a.Top - 1; i >= 0; i--)
        {
            if (a.Limbs[i] != b.Limbs[i])
                return a.Limbs[i] > b.Limbs[i] ? 1 : -1;
        }
        return 0;
    }

    private static void AddMagnitudes(in Fixed384 a, in Fixed384 b, out Fixed384 result)
    {
        result = default;
        var maxTop = a.Top >= b.Top ? a.Top : b.Top;
        ulong carry = 0ul;
        var top = 0;
        for (var i = 0; i < maxTop; i++)
        {
            var ai = i < a.Top ? a.Limbs[i] : 0ul;
            var bi = i < b.Top ? b.Limbs[i] : 0ul;
            var s1 = ai + bi;
            var c1 = s1 < ai ? 1ul : 0ul;
            var s2 = s1 + carry;
            var c2 = s2 < carry ? 1ul : 0ul;
            result.Limbs[i] = s2;
            if (s2 != 0ul)
                top = i + 1;
            carry = c1 + c2;
        }
        if (carry != 0ul && maxTop < LimbCount)
        {
            result.Limbs[maxTop] = carry;
            top = maxTop + 1;
        }
        result.Top = top;
    }

    private static void SubtractMagnitudes(in Fixed384 larger, in Fixed384 smaller, out Fixed384 result)
    {
        result = default;
        var maxTop = larger.Top;
        ulong borrow = 0ul;
        var top = 0;
        for (var i = 0; i < maxTop; i++)
        {
            var li = larger.Limbs[i];
            var si = i < smaller.Top ? smaller.Limbs[i] : 0ul;
            var d1 = li - si;
            var b1 = li < si ? 1ul : 0ul;
            var d2 = d1 - borrow;
            var b2 = d1 < borrow ? 1ul : 0ul;
            result.Limbs[i] = d2;
            if (d2 != 0ul)
                top = i + 1;
            borrow = b1 + b2;
        }
        result.Top = top;
    }
}
