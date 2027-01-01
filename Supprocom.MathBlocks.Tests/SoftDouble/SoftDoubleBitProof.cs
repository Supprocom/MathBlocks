using Soft = MathBlockSoftDouble;

namespace Supprocom.MathBlocks.Tests;

/// <summary>The proofs of the soft-double conversions, comparisons, classification, scaling and exponent extraction against the hardware.</summary>
internal static class SoftDoubleBitProof
{
    private const int ChunkSize = 1 << 20;

    // The floats: zeros, the subnormal and normal limits, infinities and NaNs of both signs. The ints: 0, 1, -1 and both limits.
    private static readonly uint[] SpecialPatterns =
    [
        0x0000_0000u, 0x8000_0000u, 0x0000_0001u, 0x8000_0001u, 0x007f_ffffu, 0x807f_ffffu, 0x0080_0000u, 0x8080_0000u,
        0x7f7f_ffffu, 0xff7f_ffffu, 0x7f80_0000u, 0xff80_0000u, 0x7fc0_0000u, 0xffc0_0000u, 0x7f80_0001u, 0xff80_0001u,
        0x7fff_ffffu, 0xffff_ffffu
    ];

    private static Outcome Run(string name, long count, int seed, int parallelism, Func<Random, string?> one)
    {
        long bad = 0, total = 0;
        var first = string.Empty;
        var gate = new Lock();
        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new Random(unchecked((seed * 7919) + (chunk * 104729) + name.Length));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long localBad = 0;
            string? localFirst = null;
            for (long i = 0; i < n; i++)
            {
                var failure = one(r);
                if (failure is not null && localBad++ == 0)
                    localFirst = failure;
            }

            lock (gate)
            {
                bad += localBad;
                total += n;
                if (localFirst is not null && first.Length == 0)
                    first = localFirst;
            }
        });
        return new Outcome(name, total, bad, first);
    }

    /// <summary>The result of one proof: the cases run and the cases that differ from the hardware.</summary>
    internal sealed record Outcome(string Name, long Count, long Mismatches, string First)
    {
        public override string ToString() =>
            $"{Name}: patterns={Count} mismatches={Mismatches}{(Mismatches > 0 ? " first=" + First : string.Empty)}";
    }

    private static string Hex(ulong v) => $"0x{v:X16}";

    private static bool BothNaNOrEqual(ulong want, ulong got) => want == got || (((want & 0x7FFFFFFFFFFFFFFFUL) > 0x7FF0000000000000UL) && got == Soft.CanonicalNaN);

    private static ulong Pat(Random r) => SoftDoubleProof.Pattern(r, r.Next(SoftDoubleProof.ClassCount));

    /// <summary>float to double over the floats of the patterns 0, step, 2 * step and so on, and the round trip back. Step 1 is all 2^32 floats.</summary>
    internal static Outcome SingleRoundTrip(uint step, int parallelism) => Sweep("FromSingle+round trip", step, parallelism, f =>
    {
        var hard = (double)BitConverter.UInt32BitsToSingle(f);
        var wantBits = SoftDoubleProof.Bits(hard);
        var got = Soft.FromSingle(f);
        var back = Soft.ToSingle(got);
        var isNan = (f & 0x7FFFFFFFU) > 0x7F800000U;
        var backOk = isNan ? back == Soft.CanonicalNaNSingle : back == f;
        return BothNaNOrEqual(wantBits, got) && backOk ? null : $"f=0x{f:X8} want=0x{wantBits:X16} got=0x{got:X16} back=0x{back:X8}";
    });

    // The check of the special patterns and of the 32-bit patterns 0, step, 2 * step and so on; it gives null or the description of a difference.
    private static Outcome Sweep(string name, uint step, int parallelism, Func<uint, string?> check)
    {
        long bad = 0;
        var first = string.Empty;
        var gate = new Lock();
        foreach (var pattern in SpecialPatterns)
        {
            if (check(pattern) is { } difference && bad++ == 0)
                first = difference;
        }

        var count = ((1L << 32) + step - 1) / step;
        Parallel.For(0, (int)((count + (1 << 24) - 1) >> 24), new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            long localBad = 0;
            string? localFirst = null;
            var end = Math.Min(count, (chunk + 1L) << 24);
            for (var index = (long)chunk << 24; index < end; index++)
            {
                if (check((uint)(index * step)) is { } difference && localBad++ == 0)
                    localFirst = difference;
            }

            lock (gate)
            {
                bad += localBad;
                if (localFirst is not null && first.Length == 0)
                    first = localFirst;
            }
        });
        return new Outcome(name, SpecialPatterns.Length + count, bad, first);
    }

    // A double near the rounding boundaries of the float conversion: a float widened, with the low 29 bits one of the halfway or neighbouring patterns.
    internal static ulong NearSingleBoundary(Random r)
    {
        var f = (uint)r.NextInt64() & 0x7FFFFFFFU;
        if (r.Next(8) == 0)
            f = (uint)r.Next(0, 0x00A00000);              // subnormal and the smallest normals
        else if (r.Next(8) == 0)
            f = 0x7F000000U + (uint)r.Next(0, 0x00800000);   // near overflow
        var wide = Soft.FromSingle(f);
        var low = r.Next(10) switch
        {
            0 => 0x10000000UL,
            1 => 0x0FFFFFFFUL,
            2 => 0x10000001UL,
            3 => 0x1FFFFFFFUL,
            4 => 0UL,
            5 => 1UL,
            6 => 0x0FFFFFFFUL & (ulong)r.NextInt64(),
            7 => 0x10000000UL | (0xFFFFFFFUL & (ulong)r.NextInt64() & (ulong)r.NextInt64()),
            _ => (ulong)r.NextInt64() & 0x1FFFFFFFUL
        };
        return (wide & ~0x1FFFFFFFUL) | low;
    }

    internal static Outcome ToSingleAgainstHardware(long count, int seed, int parallelism) => Run("ToSingle", count, seed, parallelism, r =>
    {
        var a = r.Next(3) == 0 ? Pat(r) : NearSingleBoundary(r);
        if (r.Next(2) == 0)
            a |= 1UL << 63;
        var want = BitConverter.SingleToUInt32Bits((float)SoftDoubleProof.Dbl(a));
        var got = Soft.ToSingle(a);
        var wantNan = (want & 0x7FFFFFFFU) > 0x7F800000U;
        return want == got || (wantNan && got == Soft.CanonicalNaNSingle) ? null : $"a={Hex(a)} want=0x{want:X8} got=0x{got:X8}";
    });

    private static long RandomInt64(Random r)
    {
        var bits = r.Next(0, 64);
        var v = (long)((ulong)r.NextInt64() >> (63 - bits));
        if (r.Next(4) == 0)
            v = (v << 11) | (long)(r.Next(2) == 0 ? 0x400UL : (ulong)r.NextInt64() & 0x7FFUL);
        return r.Next(2) == 0 ? v : -v;
    }

    internal static Outcome FromInt64AgainstHardware(long count, int seed, int parallelism) => Run("FromInt64", count, seed, parallelism, r =>
    {
        var v = r.Next(50) == 0 ? (r.Next(2) == 0 ? long.MinValue : long.MaxValue - r.Next(0, 3)) : RandomInt64(r);
        var want = SoftDoubleProof.Bits((double)v);
        var got = Soft.FromInt64(v);
        return want == got ? null : $"v={v} want={Hex(want)} got={Hex(got)}";
    });

    /// <summary>int to double over the ints of the patterns 0, step, 2 * step and so on. Step 1 is all 2^32 ints.</summary>
    internal static Outcome FromInt32(uint step, int parallelism) => Sweep("FromInt32", step, parallelism, bits =>
    {
        var v = (int)bits;
        var want = SoftDoubleProof.Bits(v);
        var got = Soft.FromInt32(v);
        return want == got ? null : $"v={v} want={Hex(want)} got={Hex(got)}";
    });

    private static ulong NearIntegerBoundary(Random r)
    {
        switch (r.Next(6))
        {
            case 0:
                return SoftDoubleProof.Bits((double)RandomInt64(r)) + (ulong)r.Next(-2, 3);
            case 1:
                return SoftDoubleProof.Bits(Math.ScaleB(1.0, r.Next(28, 66)) * (r.Next(2) == 0 ? 1 : -1)) + (ulong)r.Next(-3, 4);
            case 2:
                return SoftDoubleProof.Bits((r.NextDouble() - 0.5) * 8.0);
            default:
                return Pat(r);
        }
    }

    internal static Outcome ToIntegersAgainstHardware(long count, int seed, int parallelism) => Run("ToInt32+ToInt64", count, seed, parallelism, r =>
    {
        var a = NearIntegerBoundary(r);
        var x = SoftDoubleProof.Dbl(a);
        var want64 = (long)x;
        var want32 = (int)x;
        var got64 = Soft.ToInt64(a);
        var got32 = Soft.ToInt32(a);
        return want64 == got64 && want32 == got32 ? null : $"a={Hex(a)} want64={want64} got64={got64} want32={want32} got32={got32}";
    });

    internal static Outcome ComparisonsAgainstHardware(long count, int seed, int parallelism) => Run("Equal+Less+LessEqual+Unordered+TotalOrderKey", count, seed, parallelism, r =>
    {
        var a = r.Next(4) == 0 ? SoftDoubleProof.Edge[r.Next(SoftDoubleProof.Edge.Length)] : Pat(r);
        var b = r.Next(3) == 0 ? a : (r.Next(4) == 0 ? SoftDoubleProof.Edge[r.Next(SoftDoubleProof.Edge.Length)] : (r.Next(3) == 0 ? a ^ (ulong)(r.NextInt64() & 3) : Pat(r)));
        double x = SoftDoubleProof.Dbl(a), y = SoftDoubleProof.Dbl(b);
        if (Soft.Equal(a, b) != (x == y) || Soft.Less(a, b) != (x < y) || Soft.LessEqual(a, b) != (x <= y) || Soft.Unordered(a, b) != (double.IsNaN(x) || double.IsNaN(y)))
            return $"a={Hex(a)} b={Hex(b)}";
        // The total order key: monotone over the ordinary order, -0 just before +0, and the IEEE total order for every pair that has no NaN.
        if (!double.IsNaN(x) && !double.IsNaN(y))
        {
            var ka = Soft.TotalOrderKey(a);
            var kb = Soft.TotalOrderKey(b);
            var bothZero = x == 0 && y == 0;
            var expected = bothZero ? (a == b ? 0 : (a > b ? -1 : 1)) : (x < y ? -1 : (x > y ? 1 : 0));
            if (Math.Sign(ka.CompareTo(kb)) != expected)
                return $"key a={Hex(a)} b={Hex(b)} ka={ka} kb={kb}";
        }
        else if (double.IsNaN(x) && !double.IsNaN(y))
        {
            // A NaN sorts by its sign: above +inf when positive, below -inf when negative.
            var expected = (a >> 63) == 0 ? 1 : -1;
            if (Math.Sign(Soft.TotalOrderKey(a).CompareTo(Soft.TotalOrderKey(b))) != expected)
                return $"nan key a={Hex(a)} b={Hex(b)}";
        }

        return null;
    });

    internal static Outcome ClassificationAgainstHardware(long count, int seed, int parallelism) => Run("IsFinite+IsNaN+IsInfinity+IsSubnormal+IsZero+Neg+Abs+CopySign", count, seed, parallelism, r =>
    {
        var a = r.Next(4) == 0 ? SoftDoubleProof.Edge[r.Next(SoftDoubleProof.Edge.Length)] : Pat(r);
        var b = Pat(r);
        var x = SoftDoubleProof.Dbl(a);
        if (Soft.IsFinite(a) != double.IsFinite(x) || Soft.IsNaN(a) != double.IsNaN(x) || Soft.IsInfinity(a) != double.IsInfinity(x)
            || Soft.IsSubnormal(a) != double.IsSubnormal(x) || Soft.IsZero(a) != (x == 0.0))
            return $"classes a={Hex(a)}";
        if (!BothNaNOrEqual(SoftDoubleProof.Bits(-x), Soft.Neg(a)) || !BothNaNOrEqual(SoftDoubleProof.Bits(Math.Abs(x)), Soft.Abs(a))
            || !BothNaNOrEqual(SoftDoubleProof.Bits(Math.CopySign(x, SoftDoubleProof.Dbl(b))), Soft.CopySign(a, b)))
            return $"neg/abs/copysign a={Hex(a)} b={Hex(b)}";
        return null;
    });

    private static int RandomScale(Random r) => r.Next(8) switch
    {
        0 => r.Next(-4, 5),
        1 => r.Next(-60, 61),
        2 => r.Next(-1100, 1101),
        3 => r.Next(-2200, 2201),
        4 => r.Next(0, 2) == 0 ? int.MinValue + r.Next(0, 3) : int.MaxValue - r.Next(0, 3),
        5 => r.Next(-1080, -1000),
        6 => r.Next(1000, 1080),
        _ => r.Next(-100, 101)
    };

    internal static Outcome ScaleBAgainstHardware(long count, int seed, int parallelism) => Run("ScaleB", count, seed, parallelism, r =>
    {
        var a = Pat(r);
        var n = RandomScale(r);
        var want = SoftDoubleProof.Bits(Math.ScaleB(SoftDoubleProof.Dbl(a), n));
        var got = Soft.ScaleB(a, n);
        return BothNaNOrEqual(want, got) ? null : $"a={Hex(a)} n={n} want={Hex(want)} got={Hex(got)}";
    });

    internal static Outcome ExponentExtractionAgainstHardware(long count, int seed, int parallelism) => Run("ILogB+FrExp", count, seed, parallelism, r =>
    {
        var a = r.Next(4) == 0 ? SoftDoubleProof.Edge[r.Next(SoftDoubleProof.Edge.Length)] : Pat(r);
        var x = SoftDoubleProof.Dbl(a);
        var wantLog = Math.ILogB(x);
        var gotLog = Soft.ILogB(a);
        if (wantLog != gotLog)
            return $"ilogb a={Hex(a)} want={wantLog} got={gotLog}";
        var gotMantissa = Soft.FrExp(a, out var gotExponent);
        if (double.IsNaN(x))
            return gotMantissa == Soft.CanonicalNaN && gotExponent == 0 ? null : $"frexp nan a={Hex(a)}";
        if (x == 0.0 || double.IsInfinity(x))
            return gotMantissa == a && gotExponent == 0 ? null : $"frexp zero/inf a={Hex(a)}";
        var wantExponent = wantLog + 1;
        var wantMantissa = SoftDoubleProof.Bits(Math.ScaleB(x, -wantExponent));
        return gotMantissa == wantMantissa && gotExponent == wantExponent ? null : $"frexp a={Hex(a)} want={Hex(wantMantissa)}*2^{wantExponent} got={Hex(gotMantissa)}*2^{gotExponent}";
    });
}
