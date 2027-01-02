using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;
using Soft = MathBlockSoftDouble;

namespace Supprocom.MathBlocks.Tests;

/// <summary>The oracle and the stratified generators of the soft-double proof; the hardware double of the machine is the reference.</summary>
internal static class SoftDoubleProof
{
    /// <summary>One proven candidate of one operation.</summary>
    internal enum Op
    {
        Add, Sub, Mul, Div, Sqrt, Fma, FmaWords,
        Floor, Ceiling, Truncate, RoundHalfEven, RoundHalfAway,
        Neg, Abs, CopySign
    }

    /// <summary>The count of patterns checked and of mismatches against the hardware, with the first failing operands.</summary>
    internal sealed record Outcome(string Name, long Count, long Mismatches, long NanPayloadDifferences, string First)
    {
        public override string ToString() =>
            $"{Name}: patterns={Count} mismatches={Mismatches} hardware-NaN-payload-differences={NanPayloadDifferences}{(Mismatches > 0 ? " first=" + First : string.Empty)}";
    }

    internal static ulong Bits(double d) => (ulong)BitConverter.DoubleToInt64Bits(d);

    internal static double Dbl(ulong b) => BitConverter.Int64BitsToDouble((long)b);

    private static ulong Next64(Random r) => (ulong)r.NextInt64() ^ ((ulong)r.NextInt64() << 1);

    internal const int ClassCount = 9;

    /// <summary>A pattern of one exponent class with a mantissa of one of eight flavours (random, trailing zeros, runs of ones, sparse, zero, all ones, ones then zeros).</summary>
    internal static ulong Pattern(Random r, int cls)
    {
        var sign = r.Next(2) == 0 ? 0UL : 1UL << 63;
        var frac = Next64(r) & 0xFFFFFFFFFFFFFUL;
        switch (r.Next(8))
        {
            case 1:
                var kz = r.Next(0, 53);
                frac = (frac >> kz) << kz;
                break;
            case 2:
                frac = (1UL << r.Next(1, 53)) - 1;
                break;
            case 3:
                frac = 0;
                for (var i = r.Next(1, 4); i > 0; i--)
                    frac |= 1UL << r.Next(0, 52);
                break;
            case 4:
                frac = 0;
                break;
            case 5:
                frac = 0xFFFFFFFFFFFFFUL;
                break;
            case 6:
                var ones = r.Next(1, 52);
                frac = ((1UL << ones) - 1) << (52 - ones);
                break;
            default:
                break;
        }

        ulong e;
        switch (cls)
        {
            case 0: e = (ulong)r.Next(0, 0x800); break;
            case 1: e = (ulong)(0x3FF + r.Next(-60, 61)); break;
            case 2: e = 0; break;
            case 3: e = (ulong)r.Next(0x7F0, 0x800); break;
            case 4: e = (ulong)r.Next(0, 6); break;
            case 5: e = (ulong)(0x3FF + r.Next(-3, 4)); break;
            case 6: e = (ulong)r.Next(0x380, 0x480); break;
            case 7: e = r.Next(4) switch { 0 => 0UL, 1 => 1UL, 2 => 0x7FEUL, _ => 0x7FFUL }; break;
            default: e = (ulong)r.Next(0x400 - 130, 0x400 + 130); break;
        }

        return sign | (e << 52) | frac;
    }

    /// <summary>About a hundred special values: zeros, subnormal and normal boundaries, one and its neighbours, powers of two, the largest values, infinities, NaNs.</summary>
    internal static readonly ulong[] Edge = BuildEdge();

    private static ulong[] BuildEdge()
    {
        var list = new List<ulong>();
        ulong[] bases =
        [
            0UL, 1UL, 2UL, 3UL, 0x000FFFFFFFFFFFFFUL, 0x000FFFFFFFFFFFFEUL, 0x0008000000000000UL, 0x0010000000000000UL, 0x0010000000000001UL,
            0x0010000000000002UL, 0x001FFFFFFFFFFFFFUL, 0x0020000000000000UL, 0x3CA0000000000000UL, 0x3CB0000000000000UL, 0x3FE0000000000000UL,
            0x3FEFFFFFFFFFFFFFUL, 0x3FF0000000000000UL, 0x3FF0000000000001UL, 0x3FF0000000000002UL, 0x3FF8000000000000UL, 0x3FFFFFFFFFFFFFFFUL,
            0x4000000000000000UL, 0x4008000000000000UL, 0x4010000000000000UL, 0x4330000000000000UL, 0x4330000000000001UL, 0x433FFFFFFFFFFFFFUL,
            0x4340000000000000UL, 0x41DFFFFFFFC00000UL, 0x41E0000000000000UL, 0x43DFFFFFFFFFFFFFUL, 0x43E0000000000000UL, 0x7FD0000000000000UL,
            0x7FE0000000000000UL, 0x7FEFFFFFFFFFFFFEUL, 0x7FEFFFFFFFFFFFFFUL, 0x7FF0000000000000UL, 0x7FF0000000000001UL, 0x7FF7FFFFFFFFFFFFUL,
            0x7FF8000000000000UL, 0x7FF8000000000001UL, 0x7FFFFFFFFFFFFFFFUL, 0x36A0000000000000UL, 0x3810000000000000UL, 0x47EFFFFFE0000000UL,
            0x47F0000000000000UL, 0x3690000000000000UL, 0x380FFFFFFFFFFFFFUL, 0x4170000000000000UL, 0x3E70000000000000UL
        ];
        foreach (var b in bases)
        {
            list.Add(b);
            list.Add(b | (1UL << 63));
        }

        return [.. list.Distinct()];
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool Same(ulong want, ulong got, ref long nanPayload)
    {
        if (want == got)
            return true;
        var wantNan = (want & 0x7FFFFFFFFFFFFFFFUL) > 0x7FF0000000000000UL;
        if (wantNan && got == Soft.CanonicalNaN)
        {
            nanPayload++;
            return true;
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool SameNoCount(ulong want, ulong got) =>
        want == got || (((want & 0x7FFFFFFFFFFFFFFFUL) > 0x7FF0000000000000UL) && got == Soft.CanonicalNaN);

    internal static ulong SoftValue(Op op, ulong a, ulong b, ulong c) => op switch
    {
        Op.Add => Soft.Add(a, b),
        Op.Sub => Soft.Sub(a, b),
        Op.Mul => Soft.Mul(a, b),
        Op.Div => Soft.Div(a, b),
        Op.Sqrt => Soft.Sqrt(a),
        Op.Fma => Soft.Fma(a, b, c),
        Op.FmaWords => Soft.FmaWords(a, b, c),
        Op.Floor => Soft.Floor(a),
        Op.Ceiling => Soft.Ceiling(a),
        Op.Truncate => Soft.Truncate(a),
        Op.RoundHalfEven => Soft.RoundHalfEven(a),
        Op.RoundHalfAway => Soft.RoundHalfAway(a),
        Op.Neg => Soft.Neg(a),
        Op.Abs => Soft.Abs(a),
        _ => Soft.CopySign(a, b)
    };

    internal static ulong HardValue(Op op, ulong a, ulong b, ulong c)
    {
        double x = Dbl(a), y = Dbl(b), z = Dbl(c);
        return op switch
        {
            Op.Add => Bits(x + y),
            Op.Sub => Bits(x - y),
            Op.Mul => Bits(x * y),
            Op.Div => Bits(x / y),
            Op.Sqrt => Bits(Math.Sqrt(x)),
            Op.Fma or Op.FmaWords => Bits(Math.FusedMultiplyAdd(x, y, z)),
            Op.Floor => Bits(Math.Floor(x)),
            Op.Ceiling => Bits(Math.Ceiling(x)),
            Op.Truncate => Bits(Math.Truncate(x)),
            Op.RoundHalfEven => Bits(Math.Round(x, MidpointRounding.ToEven)),
            Op.RoundHalfAway => Bits(Math.Round(x, MidpointRounding.AwayFromZero)),
            Op.Neg => Bits(-x),
            Op.Abs => Bits(Math.Abs(x)),
            _ => Bits(Math.CopySign(x, y))
        };
    }

    private static int Arity(Op op) => op switch
    {
        Op.Sqrt or Op.Floor or Op.Ceiling or Op.Truncate or Op.RoundHalfEven or Op.RoundHalfAway or Op.Neg or Op.Abs => 1,
        Op.Fma or Op.FmaWords => 3,
        _ => 2
    };

    private const int ChunkSize = 1 << 20;

    // Fast deterministic SplitMix64 generator used inside the 10^8 random loops (avoids System.Random's seeded Knuth compatibility path).
    private struct SplitMix64(ulong seed)
    {
        private ulong state = seed;

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public ulong NextU64()
        {
            var z = state += 0x9E37_79B9_7F4A_7C15UL;
            z = (z ^ (z >> 30)) * 0xBF58_476D_1CE4_E5B9UL;
            z = (z ^ (z >> 27)) * 0x94D0_49BB_1331_11EBUL;
            return z ^ (z >> 31);
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public int NextInt(int exclusiveMax) => (int)(((NextU64() >> 32) * (ulong)(uint)exclusiveMax) >> 32);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public int NextRange(int inclusiveMin, int exclusiveMax) => inclusiveMin + NextInt(exclusiveMax - inclusiveMin);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static ulong PatternWithEu(ref SplitMix64 r, int cls, ulong eu)
    {
        var raw = r.NextU64();
        var sign = raw & (1UL << 63);
        var frac = raw & 0xFFFFFFFFFFFFFUL;
        var flavor = (int)((raw >> 52) & 7UL);
        var aux = (raw >> 55) & 0xFFUL;
        switch (flavor)
        {
            case 1:
                var kz = (int)((aux * 53UL) >> 8);
                frac = (frac >> kz) << kz;
                break;
            case 2:
                frac = (1UL << (1 + (int)((aux * 52UL) >> 8))) - 1UL;
                break;
            case 3:
                var s = r.NextU64();
                var k = 1 + (int)(((s >> 48) * 3UL) >> 16);
                frac = 1UL << (int)(((s & 0xFFFFUL) * 52UL) >> 16);
                if (k >= 2)
                    frac |= 1UL << (int)((((s >> 16) & 0xFFFFUL) * 52UL) >> 16);
                if (k >= 3)
                    frac |= 1UL << (int)((((s >> 32) & 0xFFFFUL) * 52UL) >> 16);
                break;
            case 4:
                frac = 0UL;
                break;
            case 5:
                frac = 0xFFFFFFFFFFFFFUL;
                break;
            case 6:
                var ones = 1 + (int)((aux * 51UL) >> 8);
                frac = ((1UL << ones) - 1UL) << (52 - ones);
                break;
            default:
                break;
        }

        var e = cls switch
        {
            0 => eu & 0x7FFUL,
            1 => (ulong)(0x3FF - 60) + ((eu * 121UL) >> 32),
            2 => 0UL,
            3 => 0x7F0UL | (eu & 0xFUL),
            4 => (eu * 6UL) >> 32,
            5 => (ulong)(0x3FF - 3) + ((eu * 7UL) >> 32),
            6 => 0x380UL | (eu & 0xFFUL),
            7 => (eu & 3UL) switch { 0 => 0UL, 1 => 1UL, 2 => 0x7FEUL, _ => 0x7FFUL },
            _ => (ulong)(0x400 - 130) + ((eu * 260UL) >> 32)
        };

        return sign | (e << 52) | frac;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static ulong PatternFast(ref SplitMix64 r, int cls) => PatternWithEu(ref r, cls, r.NextU64() >> 32);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static ulong PatternAnyClassFast(ref SplitMix64 r)
    {
        var eWord = r.NextU64();
        var cls = (int)(((eWord >> 32) * ClassCount) >> 32);
        return PatternWithEu(ref r, cls, eWord & 0xFFFFFFFFUL);
    }

#pragma warning disable MA0051 // Operation-specialized loops keep the 10^8 proof branch- and closure-free
    private static void OperandsFast(Op op, int arity, ref SplitMix64 r, out ulong a, out ulong b, out ulong c)
    {
        var ca = r.NextInt(ClassCount);
        a = PatternFast(ref r, ca);
        b = 0;
        c = 0;
        if (arity == 1)
        {
            if (op == Op.Sqrt)
            {
                var mode = r.NextInt(10);
                if (mode <= 1)
                {
                    var q = Dbl(PatternFast(ref r, 6));
                    a = Bits(q * q);
                }
                else if (mode == 2)
                {
                    var q = Dbl(PatternFast(ref r, 6));
                    a = Bits(q * q) + (ulong)r.NextRange(-2, 3);
                }
            }

            return;
        }

        var cb = r.NextInt(3) == 0 ? ca : r.NextInt(ClassCount);
        b = PatternFast(ref r, cb);
        if (arity == 2)
        {
            switch (op)
            {
                case Op.Add or Op.Sub:
                    {
                        var mode = r.NextInt(10);
                        if (mode == 0)
                            b = (a & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) + r.NextRange(-3, 4), 0, 0x7FE) << 52) ^ ((r.NextU64() & 1UL) << 63);
                        else if (mode == 1)
                            b = a ^ (r.NextU64() & 0xFFFL);
                        else if (mode == 2)
                            b = (b & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) + r.NextRange(-56, -50), 0, 0x7FE) << 52);
                        else if (mode == 3)
                            b = (b & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) - 53 + r.NextRange(-1, 3), 0, 0x7FE) << 52);
                        break;
                    }
                case Op.Mul:
                    {
                        var mode = r.NextInt(10);
                        if (mode == 0)
                            b = Bits(1.0 / Dbl(a)) ^ (r.NextU64() & 0x7L);
                        else if (mode == 1)
                            b = (b & 0x800FFFFFFFFFFFFFUL) | ((ulong)(0x3FF + r.NextRange(-2, 2)) << 52);
                        break;
                    }
                case Op.Div:
                    {
                        var mode = r.NextInt(10);
                        if (mode <= 1)
                            a = Bits(Dbl(b) * Dbl(PatternFast(ref r, 6)));
                        else if (mode == 2)
                            a = b ^ (r.NextU64() & 0x3L);
                        else if (mode == 3)
                            b = (PatternFast(ref r, 6) & 0x800FFFFFFFFFFFFFUL) | 0x3FF0000000000000UL;
                        break;
                    }
                default:
                    break;
            }

            return;
        }

        c = PatternFast(ref r, r.NextInt(ClassCount));
        var fmaMode = r.NextInt(10);
        if (fmaMode <= 4)
        {
            var product = Dbl(a) * Dbl(b);
            var productBits = Bits(product);
            if (fmaMode == 0)
                c = Bits(-product);
            else if (fmaMode == 1)
                c = Bits(-product) + (ulong)r.NextRange(-3, 4);
            else if (fmaMode == 2)
                c = (productBits & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((productBits >> 52) & 0x7FF) - r.NextRange(50, 130), 0, 0x7FE) << 52) | (c & 0xFFFFFFFFFFFFFUL);
            else if (fmaMode == 3)
                c = (c & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((productBits >> 52) & 0x7FF) + r.NextRange(-2, 3), 0, 0x7FE) << 52);
            else
                c = (c & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((productBits >> 52) & 0x7FF) + r.NextRange(0, 110), 0, 0x7FE) << 52) | (c & 0xFFFFFFFFFFFFFUL);
        }
        else if (fmaMode == 5)
        {
            c = Bits(-Math.FusedMultiplyAdd(Dbl(a), Dbl(b), 0.0)) ^ (r.NextU64() & 1UL);
        }
    }

    private static void CheckOne(Op op, ulong a, ulong b, ulong c, ref long localBad, ref long localNan, ref string? localFirst)
    {
        var want = HardValue(op, a, b, c);
        var got = SoftValue(op, a, b, c);
        if (!Same(want, got, ref localNan) && localBad++ == 0)
            localFirst = $"a=0x{a:X16} b=0x{b:X16} c=0x{c:X16} want=0x{want:X16} got=0x{got:X16}";
    }

    /// <summary>Compares one operation against the hardware over the edge list and <paramref name="count"/> stratified random cases.</summary>
    internal static Outcome RunArithmetic(Op op, long count, int seed, int parallelism)
    {
        long bad = 0, nanPayload = 0, total = 0;
        var first = string.Empty;
        var gate = new Lock();
        var arity = Arity(op);

        // The edge lists: every pair (and, for fma, every triple over a thinned list).
        {
            long localBad = 0, localNan = 0;
            string? localFirst = null;
            long edgeCount = 0;
            if (arity == 1)
            {
                foreach (var a in Edge)
                {
                    CheckOne(op, a, 0, 0, ref localBad, ref localNan, ref localFirst);
                    edgeCount++;
                }
            }
            else if (arity == 2)
            {
                foreach (var a in Edge)
                    foreach (var b in Edge)
                    {
                        CheckOne(op, a, b, 0, ref localBad, ref localNan, ref localFirst);
                        edgeCount++;
                    }
            }
            else
            {
                var thin = Edge.Where((_, i) => i % 3 == 0).ToArray();
                foreach (var a in thin)
                    foreach (var b in thin)
                        foreach (var c in Edge)
                        {
                            CheckOne(op, a, b, c, ref localBad, ref localNan, ref localFirst);
                            edgeCount++;
                        }
            }

            bad += localBad;
            nanPayload += localNan;
            total += edgeCount;
            first = localFirst ?? first;
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ ((ulong)(uint)op * 0x94D0_49BB_1331_11EBUL)));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long localBad = 0, localNan = 0;
            string? localFirst = null;
            for (long i = 0; i < n; i++)
            {
                OperandsFast(op, arity, ref r, out var a, out var b, out var c);
                CheckOne(op, a, b, c, ref localBad, ref localNan, ref localFirst);
            }

            lock (gate)
            {
                bad += localBad;
                nanPayload += localNan;
                total += n;
                if (localFirst is not null && first.Length == 0)
                    first = localFirst;
            }
        });

        return new Outcome(op.ToString(), total, bad, nanPayload, first);
    }

    private sealed class GroupSlot
    {
        public long Bad;
        public long NanPayload;
        public string First = string.Empty;

        public void Merge(long localBad, long localNan, string? localFirst)
        {
            Bad += localBad;
            NanPayload += localNan;
            if (localFirst is not null && First.Length == 0)
                First = localFirst;
        }

        public Outcome Done(string name, long total) => new(name, total, Bad, NanPayload, First);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void CheckVal(ulong want, ulong got, ulong a, ulong b, ulong c, ref long localBad, ref long localNan, ref string? localFirst)
    {
        if (Same(want, got, ref localNan) || localBad++ != 0)
            return;
        localFirst = $"a=0x{a:X16} b=0x{b:X16} c=0x{c:X16} want=0x{want:X16} got=0x{got:X16}";
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static Dictionary<Op, Outcome> RunFusedUnary(long count, int seed, int parallelism)
    {
        Op[] ops = [Op.Floor, Op.Ceiling, Op.Truncate, Op.RoundHalfEven, Op.RoundHalfAway, Op.Neg, Op.Abs];
        var slots = new GroupSlot[ops.Length];
        for (var i = 0; i < ops.Length; i++)
            slots[i] = new GroupSlot();
        var gate = new Lock();
        long edgeCount = Edge.Length;
        for (var i = 0; i < Edge.Length; i++)
        {
            var a = Edge[i];
            var x = Dbl(a);
            long b0 = 0, n0 = 0, b1 = 0, n1 = 0, b2 = 0, n2 = 0, b3 = 0, n3 = 0, b4 = 0, n4 = 0, b5 = 0, n5 = 0, b6 = 0, n6 = 0;
            string? f0 = null, f1 = null, f2 = null, f3 = null, f4 = null, f5 = null, f6 = null;
            CheckVal(Bits(Math.Floor(x)), Soft.Floor(a), a, 0, 0, ref b0, ref n0, ref f0);
            CheckVal(Bits(Math.Ceiling(x)), Soft.Ceiling(a), a, 0, 0, ref b1, ref n1, ref f1);
            CheckVal(Bits(Math.Truncate(x)), Soft.Truncate(a), a, 0, 0, ref b2, ref n2, ref f2);
            CheckVal(Bits(Math.Round(x, MidpointRounding.ToEven)), Soft.RoundHalfEven(a), a, 0, 0, ref b3, ref n3, ref f3);
            CheckVal(Bits(Math.Round(x, MidpointRounding.AwayFromZero)), Soft.RoundHalfAway(a), a, 0, 0, ref b4, ref n4, ref f4);
            CheckVal(Bits(-x), Soft.Neg(a), a, 0, 0, ref b5, ref n5, ref f5);
            CheckVal(Bits(Math.Abs(x)), Soft.Abs(a), a, 0, 0, ref b6, ref n6, ref f6);
            slots[0].Merge(b0, n0, f0);
            slots[1].Merge(b1, n1, f1);
            slots[2].Merge(b2, n2, f2);
            slots[3].Merge(b3, n3, f3);
            slots[4].Merge(b4, n4, f4);
            slots[5].Merge(b5, n5, f5);
            slots[6].Merge(b6, n6, f6);
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0xA1B2_C3D4_E5F6_0718UL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long b0 = 0, n0 = 0, b1 = 0, n1 = 0, b2 = 0, n2 = 0, b3 = 0, n3 = 0, b4 = 0, n4 = 0, b5 = 0, n5 = 0, b6 = 0, n6 = 0;
            string? f0 = null, f1 = null, f2 = null, f3 = null, f4 = null, f5 = null, f6 = null;
            for (long i = 0; i < n; i++)
            {
                var a = PatternAnyClassFast(ref r);
                var x = Dbl(a);
                CheckVal(Bits(Math.Floor(x)), Soft.Floor(a), a, 0, 0, ref b0, ref n0, ref f0);
                CheckVal(Bits(Math.Ceiling(x)), Soft.Ceiling(a), a, 0, 0, ref b1, ref n1, ref f1);
                CheckVal(Bits(Math.Truncate(x)), Soft.Truncate(a), a, 0, 0, ref b2, ref n2, ref f2);
                CheckVal(Bits(Math.Round(x, MidpointRounding.ToEven)), Soft.RoundHalfEven(a), a, 0, 0, ref b3, ref n3, ref f3);
                CheckVal(Bits(Math.Round(x, MidpointRounding.AwayFromZero)), Soft.RoundHalfAway(a), a, 0, 0, ref b4, ref n4, ref f4);
                CheckVal(Bits(-x), Soft.Neg(a), a, 0, 0, ref b5, ref n5, ref f5);
                CheckVal(Bits(Math.Abs(x)), Soft.Abs(a), a, 0, 0, ref b6, ref n6, ref f6);
            }

            lock (gate)
            {
                slots[0].Merge(b0, n0, f0);
                slots[1].Merge(b1, n1, f1);
                slots[2].Merge(b2, n2, f2);
                slots[3].Merge(b3, n3, f3);
                slots[4].Merge(b4, n4, f4);
                slots[5].Merge(b5, n5, f5);
                slots[6].Merge(b6, n6, f6);
            }
        });

        var total = edgeCount + count;
        var map = new Dictionary<Op, Outcome>(ops.Length);
        for (var i = 0; i < ops.Length; i++)
            map[ops[i]] = slots[i].Done(ops[i].ToString(), total);
        return map;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static (Outcome Add, Outcome Sub, Outcome CopySign) RunFusedAddSubCopySign(long count, int seed, int parallelism)
    {
        var addSlot = new GroupSlot();
        var subSlot = new GroupSlot();
        var copySlot = new GroupSlot();
        var gate = new Lock();
        long edgeCount = (long)Edge.Length * Edge.Length;
        for (var i = 0; i < Edge.Length; i++)
        {
            var a = Edge[i];
            var x = Dbl(a);
            for (var j = 0; j < Edge.Length; j++)
            {
                var b = Edge[j];
                var y = Dbl(b);
                long ba = 0, na = 0, bs = 0, ns = 0, bc = 0, nc = 0;
                string? fa = null, fs = null, fc = null;
                CheckVal(Bits(x + y), Soft.Add(a, b), a, b, 0, ref ba, ref na, ref fa);
                CheckVal(Bits(x - y), Soft.Sub(a, b), a, b, 0, ref bs, ref ns, ref fs);
                CheckVal(Bits(Math.CopySign(x, y)), Soft.CopySign(a, b), a, b, 0, ref bc, ref nc, ref fc);
                addSlot.Merge(ba, na, fa);
                subSlot.Merge(bs, ns, fs);
                copySlot.Merge(bc, nc, fc);
            }
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        _ = Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0x1357_9BDF_2468_ACE0UL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long ba = 0, na = 0, bs = 0, ns = 0, bc = 0, nc = 0;
            string? fa = null, fs = null, fc = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var ca = (int)(((mWord & 0xFFFFUL) * ClassCount) >> 16);
                var cbScaled = ((mWord >> 16) & 0xFFFFUL) * 3UL;
                var cb = (cbScaled >> 16) == 0UL ? ca : (int)(((cbScaled & 0xFFFFUL) * ClassCount) >> 16);
                var mode = (int)((((mWord >> 32) & 0xFFFFUL) * 10UL) >> 16);
                var ex = (mWord >> 48) & 0xFFFFUL;
                var a = PatternFast(ref r, ca);
                var bRaw = PatternFast(ref r, cb);
                var x = Dbl(a);
                CheckVal(Bits(Math.CopySign(x, Dbl(bRaw))), Soft.CopySign(a, bRaw), a, bRaw, 0, ref bc, ref nc, ref fc);
                var b = bRaw;
                if (mode == 0)
                    b = (a & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) - 3 + (int)(((ex & 0x7FFFUL) * 7UL) >> 15), 0, 0x7FE) << 52) ^ ((ex >> 15) << 63);
                else if (mode == 1)
                    b = a ^ (ex & 0xFFFL);
                else if (mode == 2)
                    b = (b & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) - 56 + (int)((ex * 6UL) >> 16), 0, 0x7FE) << 52);
                else if (mode == 3)
                    b = (b & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) - 54 + (int)((ex * 4UL) >> 16), 0, 0x7FE) << 52);
                var y = Dbl(b);
                CheckVal(Bits(x + y), Soft.Add(a, b), a, b, 0, ref ba, ref na, ref fa);
                CheckVal(Bits(x - y), Soft.Sub(a, b), a, b, 0, ref bs, ref ns, ref fs);
            }

            lock (gate)
            {
                addSlot.Merge(ba, na, fa);
                subSlot.Merge(bs, ns, fs);
                copySlot.Merge(bc, nc, fc);
            }
        });

        var total = edgeCount + count;
        return (addSlot.Done(nameof(Op.Add), total), subSlot.Done(nameof(Op.Sub), total), copySlot.Done(nameof(Op.CopySign), total));
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static (Outcome Fma, Outcome FmaWords) RunFusedFma(long count, int seed, int parallelism)
    {
        var fmaSlot = new GroupSlot();
        var wordsSlot = new GroupSlot();
        var gate = new Lock();
        var thin = Edge.Where((_, i) => i % 3 == 0).ToArray();
        long edgeCount = (long)thin.Length * thin.Length * Edge.Length;
        for (var i = 0; i < thin.Length; i++)
        {
            var a = thin[i];
            var x = Dbl(a);
            for (var j = 0; j < thin.Length; j++)
            {
                var b = thin[j];
                var y = Dbl(b);
                long bf = 0, nf = 0, bw = 0, nw = 0;
                string? ff = null, fw = null;
                for (var k = 0; k < Edge.Length; k++)
                {
                    var c = Edge[k];
                    var want = Bits(Math.FusedMultiplyAdd(x, y, Dbl(c)));
                    CheckVal(want, Soft.Fma(a, b, c), a, b, c, ref bf, ref nf, ref ff);
                    CheckVal(want, Soft.FmaWords(a, b, c), a, b, c, ref bw, ref nw, ref fw);
                }

                fmaSlot.Merge(bf, nf, ff);
                wordsSlot.Merge(bw, nw, fw);
            }
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0x51ED_270B_7A3B_91C5UL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long bf = 0, nf = 0, bw = 0, nw = 0;
            string? ff = null, fw = null;
            for (long i = 0; i < n; i++)
            {
                var m1 = r.NextU64();
                var ca = (int)(((m1 & 0xFFFFUL) * ClassCount) >> 16);
                var cbScaled = ((m1 >> 16) & 0xFFFFUL) * 3UL;
                var cb = (cbScaled >> 16) == 0UL ? ca : (int)(((cbScaled & 0xFFFFUL) * ClassCount) >> 16);
                var cc = (int)((((m1 >> 32) & 0xFFFFUL) * ClassCount) >> 16);
                var fmaMode = (int)((((m1 >> 48) & 0xFFFFUL) * 10UL) >> 16);
                var a = PatternFast(ref r, ca);
                var b = PatternFast(ref r, cb);
                var x = Dbl(a);
                var y = Dbl(b);
                ulong c;
                if (fmaMode <= 4)
                {
                    var product = x * y;
                    if (fmaMode == 0)
                    {
                        c = Bits(-product);
                    }
                    else if (fmaMode == 1)
                    {
                        c = Bits(-product) + (ulong)(-3 + r.NextInt(7));
                    }
                    else
                    {
                        c = PatternFast(ref r, cc);
                        var productBits = Bits(product);
                        if (fmaMode == 2)
                            c = (productBits & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((productBits >> 52) & 0x7FF) - (50 + r.NextInt(80)), 0, 0x7FE) << 52) | (c & 0xFFFFFFFFFFFFFUL);
                        else if (fmaMode == 3)
                            c = (c & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((productBits >> 52) & 0x7FF) - 2 + r.NextInt(5), 0, 0x7FE) << 52);
                        else
                            c = (c & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((productBits >> 52) & 0x7FF) + r.NextInt(110), 0, 0x7FE) << 52) | (c & 0xFFFFFFFFFFFFFUL);
                    }
                }
                else if (fmaMode == 5)
                {
                    c = Bits(-Math.FusedMultiplyAdd(x, y, 0.0)) ^ (r.NextU64() & 1UL);
                }
                else
                {
                    c = PatternFast(ref r, cc);
                }

                var want = Bits(Math.FusedMultiplyAdd(x, y, Dbl(c)));
                CheckVal(want, Soft.Fma(a, b, c), a, b, c, ref bf, ref nf, ref ff);
                CheckVal(want, Soft.FmaWords(a, b, c), a, b, c, ref bw, ref nw, ref fw);
            }

            lock (gate)
            {
                fmaSlot.Merge(bf, nf, ff);
                wordsSlot.Merge(bw, nw, fw);
            }
        });

        var total = edgeCount + count;
        return (fmaSlot.Done(nameof(Op.Fma), total), wordsSlot.Done(nameof(Op.FmaWords), total));
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static Outcome RunMul(long count, int seed, int parallelism)
    {
        var slot = new GroupSlot();
        var gate = new Lock();
        long edgeCount = (long)Edge.Length * Edge.Length;
        for (var i = 0; i < Edge.Length; i++)
        {
            var a = Edge[i];
            var x = Dbl(a);
            long b0 = 0, n0 = 0;
            string? f0 = null;
            for (var j = 0; j < Edge.Length; j++)
            {
                var b = Edge[j];
                CheckVal(Bits(x * Dbl(b)), Soft.Mul(a, b), a, b, 0, ref b0, ref n0, ref f0);
            }

            slot.Merge(b0, n0, f0);
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ ((ulong)(uint)Op.Mul * 0x94D0_49BB_1331_11EBUL)));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long b0 = 0, n0 = 0;
            string? f0 = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var ca = (int)(((mWord & 0xFFFFUL) * ClassCount) >> 16);
                var cbScaled = ((mWord >> 16) & 0xFFFFUL) * 3UL;
                var cb = (cbScaled >> 16) == 0UL ? ca : (int)(((cbScaled & 0xFFFFUL) * ClassCount) >> 16);
                var mode = (int)((((mWord >> 32) & 0xFFFFUL) * 10UL) >> 16);
                var ex = (mWord >> 48) & 0xFFFFUL;
                var a = PatternFast(ref r, ca);
                var x = Dbl(a);
                ulong b;
                if (mode == 0)
                {
                    b = Bits(1.0 / x) ^ (ex & 0x7UL);
                }
                else
                {
                    b = PatternFast(ref r, cb);
                    if (mode == 1)
                        b = (b & 0x800FFFFFFFFFFFFFUL) | ((ulong)(0x3FF - 2 + (int)((ex * 4UL) >> 16)) << 52);
                }

                CheckVal(Bits(x * Dbl(b)), Soft.Mul(a, b), a, b, 0, ref b0, ref n0, ref f0);
            }

            lock (gate)
                slot.Merge(b0, n0, f0);
        });

        return slot.Done(nameof(Op.Mul), edgeCount + count);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static Outcome RunDiv(long count, int seed, int parallelism)
    {
        var slot = new GroupSlot();
        var gate = new Lock();
        long edgeCount = (long)Edge.Length * Edge.Length;
        for (var i = 0; i < Edge.Length; i++)
        {
            var a = Edge[i];
            var x = Dbl(a);
            long b0 = 0, n0 = 0;
            string? f0 = null;
            for (var j = 0; j < Edge.Length; j++)
            {
                var b = Edge[j];
                CheckVal(Bits(x / Dbl(b)), Soft.Div(a, b), a, b, 0, ref b0, ref n0, ref f0);
            }

            slot.Merge(b0, n0, f0);
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ ((ulong)(uint)Op.Div * 0x94D0_49BB_1331_11EBUL)));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long b0 = 0, n0 = 0;
            string? f0 = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var ca = (int)(((mWord & 0xFFFFUL) * ClassCount) >> 16);
                var cbScaled = ((mWord >> 16) & 0xFFFFUL) * 3UL;
                var cb = (cbScaled >> 16) == 0UL ? ca : (int)(((cbScaled & 0xFFFFUL) * ClassCount) >> 16);
                var mode = (int)((((mWord >> 32) & 0xFFFFUL) * 10UL) >> 16);
                var ex = (mWord >> 48) & 0xFFFFUL;
                ulong a, b;
                if (mode <= 1)
                {
                    b = PatternFast(ref r, cb);
                    a = Bits(Dbl(b) * Dbl(PatternFast(ref r, 6)));
                }
                else if (mode == 2)
                {
                    b = PatternFast(ref r, cb);
                    a = b ^ (ex & 0x3UL);
                }
                else if (mode == 3)
                {
                    a = PatternFast(ref r, ca);
                    b = (PatternFast(ref r, 6) & 0x800FFFFFFFFFFFFFUL) | 0x3FF0000000000000UL;
                }
                else
                {
                    a = PatternFast(ref r, ca);
                    b = PatternFast(ref r, cb);
                }

                CheckVal(Bits(Dbl(a) / Dbl(b)), Soft.Div(a, b), a, b, 0, ref b0, ref n0, ref f0);
            }

            lock (gate)
                slot.Merge(b0, n0, f0);
        });

        return slot.Done(nameof(Op.Div), edgeCount + count);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static Outcome RunSqrt(long count, int seed, int parallelism)
    {
        var slot = new GroupSlot();
        var gate = new Lock();
        long edgeCount = Edge.Length;
        for (var i = 0; i < Edge.Length; i++)
        {
            var a = Edge[i];
            long b0 = 0, n0 = 0;
            string? f0 = null;
            CheckVal(Bits(Math.Sqrt(Dbl(a))), Soft.Sqrt(a), a, 0, 0, ref b0, ref n0, ref f0);
            slot.Merge(b0, n0, f0);
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ ((ulong)(uint)Op.Sqrt * 0x94D0_49BB_1331_11EBUL)));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long b0 = 0, n0 = 0;
            string? f0 = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var mode = (int)(((mWord & 0xFFFFUL) * 10UL) >> 16);
                ulong a;
                if (mode <= 1)
                {
                    var q = Dbl(PatternFast(ref r, 6));
                    a = Bits(q * q);
                }
                else if (mode == 2)
                {
                    var q = Dbl(PatternFast(ref r, 6));
                    var delta = -2 + (int)((((mWord >> 16) & 0xFFFFUL) * 5UL) >> 16);
                    a = Bits(q * q) + (ulong)delta;
                }
                else
                {
                    var ca = (int)((((mWord >> 16) & 0xFFFFUL) * ClassCount) >> 16);
                    a = PatternFast(ref r, ca);
                }

                CheckVal(Bits(Math.Sqrt(Dbl(a))), Soft.Sqrt(a), a, 0, 0, ref b0, ref n0, ref f0);
            }

            lock (gate)
                slot.Merge(b0, n0, f0);
        });

        return slot.Done(nameof(Op.Sqrt), edgeCount + count);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static Outcome RunCopySign(long count, int seed, int parallelism)
    {
        var slot = new GroupSlot();
        var gate = new Lock();
        long edgeCount = (long)Edge.Length * Edge.Length;
        for (var i = 0; i < Edge.Length; i++)
        {
            var a = Edge[i];
            var x = Dbl(a);
            long b0 = 0, n0 = 0;
            string? f0 = null;
            for (var j = 0; j < Edge.Length; j++)
            {
                var b = Edge[j];
                CheckVal(Bits(Math.CopySign(x, Dbl(b))), Soft.CopySign(a, b), a, b, 0, ref b0, ref n0, ref f0);
            }

            slot.Merge(b0, n0, f0);
        }

        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ ((ulong)(uint)Op.CopySign * 0x94D0_49BB_1331_11EBUL)));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long b0 = 0, n0 = 0;
            string? f0 = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var ca = (int)(((mWord & 0xFFFFUL) * ClassCount) >> 16);
                var cbScaled = ((mWord >> 16) & 0xFFFFUL) * 3UL;
                var cb = (cbScaled >> 16) == 0UL ? ca : (int)(((cbScaled & 0xFFFFUL) * ClassCount) >> 16);
                var a = PatternFast(ref r, ca);
                var b = PatternFast(ref r, cb);
                CheckVal(Bits(Math.CopySign(Dbl(a), Dbl(b))), Soft.CopySign(a, b), a, b, 0, ref b0, ref n0, ref f0);
            }

            lock (gate)
                slot.Merge(b0, n0, f0);
        });

        return slot.Done(nameof(Op.CopySign), edgeCount + count);
    }

    private sealed class BitSlot
    {
        public long Bad;
        public string First = string.Empty;

        public void Merge(long localBad, string? localFirst)
        {
            Bad += localBad;
            if (localFirst is not null && First.Length == 0)
                First = localFirst;
        }

        public SoftDoubleBitProof.Outcome Done(string name, long total) => new(name, total, Bad, First);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void CheckSingleHiByte(int hiByte, out long localBad, out string? localFirst)
    {
        localBad = 0;
        localFirst = null;
        var start = (uint)hiByte << 24;
        if (hiByte is 0x7F or 0xFF)
        {
            for (uint low = 0U; low < (1U << 24); low++)
            {
                var f = start | low;
                var want = Bits((double)BitConverter.UInt32BitsToSingle(f));
                var got = Soft.FromSingle(f);
                var back = Soft.ToSingle(got);
                var isNan = (f & 0x7FFFFFFFU) > 0x7F800000U;
                var backOk = isNan ? back == Soft.CanonicalNaNSingle : back == f;
                if ((!SameNoCount(want, got) || !backOk) && localBad++ == 0)
                    localFirst = $"f=0x{f:X8} want=0x{want:X16} got=0x{got:X16} back=0x{back:X8}";
            }

            return;
        }

        bool hasMismatch;
        if (Avx.IsSupported)
        {
            var fVec = Vector128.Create(start, start + 1U, start + 2U, start + 3U);
            var stepVec = Vector128.Create(4U);
            var diffVec = Vector256<ulong>.Zero;
            var backDiff = 0U;
            for (uint low = 0U; low < (1U << 24); low += 4U)
            {
                var f0 = start + low;
                var wantVec = Avx.ConvertToVector256Double(fVec.AsSingle()).AsUInt64();
                var g0 = Soft.FromSingle(f0);
                var g1 = Soft.FromSingle(f0 + 1U);
                var g2 = Soft.FromSingle(f0 + 2U);
                var g3 = Soft.FromSingle(f0 + 3U);
                var b0 = Soft.ToSingle(g0);
                var b1 = Soft.ToSingle(g1);
                var b2 = Soft.ToSingle(g2);
                var b3 = Soft.ToSingle(g3);
                diffVec |= wantVec ^ Vector256.Create(g0, g1, g2, g3);
                backDiff |= (b0 ^ f0) | (b1 ^ (f0 + 1U)) | (b2 ^ (f0 + 2U)) | (b3 ^ (f0 + 3U));
                fVec += stepVec;
            }

            hasMismatch = (diffVec.GetElement(0) | diffVec.GetElement(1) | diffVec.GetElement(2) | diffVec.GetElement(3) | backDiff) != 0UL;
        }
        else
        {
            var diff = 0UL;
            var backDiff = 0U;
            for (uint low = 0U; low < (1U << 24); low += 4U)
            {
                var f0 = start + low;
                var g0 = Soft.FromSingle(f0);
                var g1 = Soft.FromSingle(f0 + 1U);
                var g2 = Soft.FromSingle(f0 + 2U);
                var g3 = Soft.FromSingle(f0 + 3U);
                var b0 = Soft.ToSingle(g0);
                var b1 = Soft.ToSingle(g1);
                var b2 = Soft.ToSingle(g2);
                var b3 = Soft.ToSingle(g3);
                diff |= (Bits((double)BitConverter.UInt32BitsToSingle(f0)) ^ g0)
                    | (Bits((double)BitConverter.UInt32BitsToSingle(f0 + 1U)) ^ g1)
                    | (Bits((double)BitConverter.UInt32BitsToSingle(f0 + 2U)) ^ g2)
                    | (Bits((double)BitConverter.UInt32BitsToSingle(f0 + 3U)) ^ g3);
                backDiff |= (b0 ^ f0) | (b1 ^ (f0 + 1U)) | (b2 ^ (f0 + 2U)) | (b3 ^ (f0 + 3U));
            }

            hasMismatch = (diff | backDiff) != 0UL;
        }

        if (!hasMismatch)
            return;

        for (uint low = 0U; low < (1U << 24); low++)
        {
            var f = start | low;
            var want = Bits((double)BitConverter.UInt32BitsToSingle(f));
            var got = Soft.FromSingle(f);
            var back = Soft.ToSingle(got);
            if ((want != got || back != f) && localBad++ == 0)
                localFirst = $"f=0x{f:X8} want=0x{want:X16} got=0x{got:X16} back=0x{back:X8}";
        }
    }

    internal static SoftDoubleBitProof.Outcome RunSingleRoundTripExhaustiveFast(int parallelism)
    {
        var slot = new BitSlot();
        var gate = new Lock();
        Parallel.For(0, 256, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, hiByte =>
        {
            CheckSingleHiByte(hiByte, out var localBad, out var localFirst);
            lock (gate)
                slot.Merge(localBad, localFirst);
        });
        return slot.Done("FromSingle+round trip, all 2^32 floats", 1L << 32);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void CheckInt32HiByte(int hiByte, out long localBad, out string? localFirst)
    {
        localBad = 0;
        localFirst = null;
        var start = unchecked((int)((uint)hiByte << 24));
        bool hasMismatch;
        if (Avx.IsSupported)
        {
            var vVec = Vector128.Create(start, start + 1, start + 2, start + 3);
            var stepVec = Vector128.Create(4);
            var diffVec = Vector256<ulong>.Zero;
            for (var low = 0; low < (1 << 24); low += 4)
            {
                var v0 = start + low;
                var wantVec = Avx.ConvertToVector256Double(vVec).AsUInt64();
                var g0 = Soft.FromInt32(v0);
                var g1 = Soft.FromInt32(v0 + 1);
                var g2 = Soft.FromInt32(v0 + 2);
                var g3 = Soft.FromInt32(v0 + 3);
                diffVec |= wantVec ^ Vector256.Create(g0, g1, g2, g3);
                vVec += stepVec;
            }

            hasMismatch = (diffVec.GetElement(0) | diffVec.GetElement(1) | diffVec.GetElement(2) | diffVec.GetElement(3)) != 0UL;
        }
        else
        {
            var diff = 0UL;
            for (var low = 0; low < (1 << 24); low += 4)
            {
                var v0 = start + low;
                diff |= (Bits(v0) ^ Soft.FromInt32(v0))
                    | (Bits(v0 + 1) ^ Soft.FromInt32(v0 + 1))
                    | (Bits(v0 + 2) ^ Soft.FromInt32(v0 + 2))
                    | (Bits(v0 + 3) ^ Soft.FromInt32(v0 + 3));
            }

            hasMismatch = diff != 0UL;
        }

        if (!hasMismatch)
            return;

        for (var low = 0; low < (1 << 24); low++)
        {
            var v = start + low;
            var want = Bits(v);
            var got = Soft.FromInt32(v);
            if (want != got && localBad++ == 0)
                localFirst = $"v={v} want=0x{want:X16} got=0x{got:X16}";
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void CheckSingleAndInt32HiByte(
        int hiByte,
        out long singleBad,
        out string? singleFirst,
        out long intBad,
        out string? intFirst)
    {
        if (hiByte is 0x7F or 0xFF || !Avx.IsSupported)
        {
            CheckSingleHiByte(hiByte, out singleBad, out singleFirst);
            CheckInt32HiByte(hiByte, out intBad, out intFirst);
            return;
        }

        singleBad = 0;
        singleFirst = null;
        intBad = 0;
        intFirst = null;
        var start = (uint)hiByte << 24;
        var uVec = Vector128.Create(start, start + 1U, start + 2U, start + 3U);
        var stepVec = Vector128.Create(4U);
        var singleDiffVec = Vector256<ulong>.Zero;
        var intDiffVec = Vector256<ulong>.Zero;
        var backDiff = 0U;
        for (uint low = 0U; low < (1U << 24); low += 4U)
        {
            var u0 = start + low;
            var wantSingleVec = Avx.ConvertToVector256Double(uVec.AsSingle()).AsUInt64();
            var wantIntVec = Avx.ConvertToVector256Double(uVec.AsInt32()).AsUInt64();
            var g0 = Soft.FromSingle(u0);
            var g1 = Soft.FromSingle(u0 + 1U);
            var g2 = Soft.FromSingle(u0 + 2U);
            var g3 = Soft.FromSingle(u0 + 3U);
            var b0 = Soft.ToSingle(g0);
            var b1 = Soft.ToSingle(g1);
            var b2 = Soft.ToSingle(g2);
            var b3 = Soft.ToSingle(g3);
            var v0 = unchecked((int)u0);
            var i0 = Soft.FromInt32(v0);
            var i1 = Soft.FromInt32(v0 + 1);
            var i2 = Soft.FromInt32(v0 + 2);
            var i3 = Soft.FromInt32(v0 + 3);
            singleDiffVec |= wantSingleVec ^ Vector256.Create(g0, g1, g2, g3);
            backDiff |= (b0 ^ u0) | (b1 ^ (u0 + 1U)) | (b2 ^ (u0 + 2U)) | (b3 ^ (u0 + 3U));
            intDiffVec |= wantIntVec ^ Vector256.Create(i0, i1, i2, i3);
            uVec += stepVec;
        }

        if ((singleDiffVec.GetElement(0) | singleDiffVec.GetElement(1) | singleDiffVec.GetElement(2) | singleDiffVec.GetElement(3) | backDiff) != 0UL)
            CheckSingleHiByte(hiByte, out singleBad, out singleFirst);
        if ((intDiffVec.GetElement(0) | intDiffVec.GetElement(1) | intDiffVec.GetElement(2) | intDiffVec.GetElement(3)) != 0UL)
            CheckInt32HiByte(hiByte, out intBad, out intFirst);
    }

    internal static (SoftDoubleBitProof.Outcome Single, SoftDoubleBitProof.Outcome Int32) RunFusedExhaustiveSingleAndInt32Fast(int parallelism)
    {
        var singleSlot = new BitSlot();
        var intSlot = new BitSlot();
        var gate = new Lock();
        _ = Parallel.For(0, 256, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, hiByte =>
        {
            CheckSingleAndInt32HiByte(hiByte, out var singleBad, out var singleFirst, out var intBad, out var intFirst);
            lock (gate)
            {
                singleSlot.Merge(singleBad, singleFirst);
                intSlot.Merge(intBad, intFirst);
            }
        });
        return (
            singleSlot.Done("FromSingle+round trip, all 2^32 floats", 1L << 32),
            intSlot.Done("FromInt32, all 2^32 ints", 1L << 32));
    }

    internal static SoftDoubleBitProof.Outcome RunFromInt32ExhaustiveFast(int parallelism)
    {
        var slot = new BitSlot();
        var gate = new Lock();
        Parallel.For(0, 256, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, hiByte =>
        {
            CheckInt32HiByte(hiByte, out var localBad, out var localFirst);
            lock (gate)
                slot.Merge(localBad, localFirst);
        });
        return slot.Done("FromInt32, all 2^32 ints", 1L << 32);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static ulong NearSingleBoundaryFast(ref SplitMix64 r, ulong mWord)
    {
        var f = (uint)r.NextU64() & 0x7FFFFFFFU;
        if (((mWord >> 17) & 7UL) == 0UL)
            f = (uint)(((r.NextU64() >> 32) * 0x00A00000UL) >> 32);
        else if (((mWord >> 20) & 7UL) == 0UL)
            f = 0x7F000000U + (uint)(r.NextU64() & 0x007FFFFFUL);
        var wide = Soft.FromSingle(f);
        var lowMode = (int)((((mWord >> 23) & 0xFFFFUL) * 10UL) >> 16);
        var low = lowMode switch
        {
            0 => 0x10000000UL,
            1 => 0x0FFFFFFFUL,
            2 => 0x10000001UL,
            3 => 0x1FFFFFFFUL,
            4 => 0UL,
            5 => 1UL,
            6 => 0x0FFFFFFFUL & r.NextU64(),
            7 => 0x10000000UL | (0xFFFFFFFUL & r.NextU64() & r.NextU64()),
            _ => r.NextU64() & 0x1FFFFFFFUL
        };
        return (wide & ~0x1FFFFFFFUL) | low;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static SoftDoubleBitProof.Outcome RunToSingleFast(long count, int seed, int parallelism)
    {
        var slot = new BitSlot();
        var gate = new Lock();
        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0x3C6E_F372_FE94_F82BUL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long localBad = 0;
            string? localFirst = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var a = (((mWord & 0xFFFFUL) * 3UL) >> 16) == 0UL ? PatternAnyClassFast(ref r) : NearSingleBoundaryFast(ref r, mWord);
                if ((mWord & (1UL << 16)) != 0UL)
                    a |= 1UL << 63;
                var want = BitConverter.SingleToUInt32Bits((float)Dbl(a));
                var got = Soft.ToSingle(a);
                var ok = want == got || (((want & 0x7FFFFFFFU) > 0x7F800000U) && got == Soft.CanonicalNaNSingle);
                if (!ok && localBad++ == 0)
                    localFirst = $"a=0x{a:X16} want=0x{want:X8} got=0x{got:X8}";
            }

            lock (gate)
                slot.Merge(localBad, localFirst);
        });
        return slot.Done("ToSingle", count);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static long RandomInt64Fast(ref SplitMix64 r)
    {
        var m = r.NextU64();
        var bits = (int)(m & 63UL);
        var v = (long)((r.NextU64() & 0x7FFFFFFFFFFFFFFFUL) >> (63 - bits));
        if ((m & 0xC0UL) == 0UL)
        {
            var lo = (m & 0x100UL) == 0UL ? 0x400UL : ((m >> 9) & 0x7FFUL);
            v = (v << 11) | (long)lo;
        }

        return (m & 0x100000UL) == 0UL ? v : -v;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static SoftDoubleBitProof.Outcome RunFromInt64Fast(long count, int seed, int parallelism)
    {
        var slot = new BitSlot();
        var gate = new Lock();
        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0xA54F_F53A_5F1D_36F1UL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long localBad = 0;
            string? localFirst = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                long v;
                if ((((mWord & 0xFFFFUL) * 50UL) >> 16) == 0UL)
                    v = (mWord & (1UL << 16)) == 0UL ? long.MinValue : long.MaxValue - (long)((((mWord >> 17) & 0xFFFFUL) * 3UL) >> 16);
                else
                    v = RandomInt64Fast(ref r);
                var want = Bits(v);
                var got = Soft.FromInt64(v);
                if (want != got && localBad++ == 0)
                    localFirst = $"v={v} want=0x{want:X16} got=0x{got:X16}";
            }

            lock (gate)
                slot.Merge(localBad, localFirst);
        });
        return slot.Done("FromInt64", count);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static SoftDoubleBitProof.Outcome RunToIntegersFast(long count, int seed, int parallelism)
    {
        var slot = new BitSlot();
        var gate = new Lock();
        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0x510E_527F_ADE6_82D1UL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long localBad = 0;
            string? localFirst = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var mode = (int)(((mWord & 0xFFFFUL) * 6UL) >> 16);
                var ex = mWord >> 16;
                ulong a;
                if (mode == 0)
                    a = Bits(RandomInt64Fast(ref r)) + (ulong)(-2 + (int)(((ex & 0xFFFFUL) * 5UL) >> 16));
                else if (mode == 1)
                    a = Bits(Math.ScaleB(1.0, 28 + (int)(((ex & 0xFFFFUL) * 38UL) >> 16)) * ((ex & 0x10000UL) == 0UL ? 1.0 : -1.0)) + (ulong)(-3 + (int)((((ex >> 17) & 0xFFFFUL) * 7UL) >> 16));
                else if (mode == 2)
                    a = Bits((((r.NextU64() >> 11) * (1.0 / (1UL << 53))) - 0.5) * 8.0);
                else
                    a = PatternAnyClassFast(ref r);
                var x = Dbl(a);
                var want64 = (long)x;
                var want32 = (int)x;
                var got64 = Soft.ToInt64(a);
                var got32 = Soft.ToInt32(a);
                if ((want64 != got64 || want32 != got32) && localBad++ == 0)
                    localFirst = $"a=0x{a:X16} want64={want64} got64={got64} want32={want32} got32={got32}";
            }

            lock (gate)
                slot.Merge(localBad, localFirst);
        });
        return slot.Done("ToInt32+ToInt64", count);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static SoftDoubleBitProof.Outcome RunScaleBFast(long count, int seed, int parallelism)
    {
        var slot = new BitSlot();
        var gate = new Lock();
        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0x9B05_688C_2B3E_6C1FUL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long localBad = 0;
            string? localFirst = null;
            for (long i = 0; i < n; i++)
            {
                var a = PatternAnyClassFast(ref r);
                var mWord = r.NextU64();
                var ex = (mWord >> 3) & 0xFFFFFFFFUL;
                var scale = (int)(mWord & 7UL) switch
                {
                    0 => -4 + (int)((ex * 9UL) >> 32),
                    1 => -60 + (int)((ex * 121UL) >> 32),
                    2 => -1100 + (int)((ex * 2201UL) >> 32),
                    3 => -2200 + (int)((ex * 4401UL) >> 32),
                    4 => (ex & 1UL) == 0UL ? int.MinValue + (int)(((ex >> 1) * 3UL) >> 31) : int.MaxValue - (int)(((ex >> 1) * 3UL) >> 31),
                    5 => -1080 + (int)((ex * 80UL) >> 32),
                    6 => 1000 + (int)((ex * 80UL) >> 32),
                    _ => -100 + (int)((ex * 201UL) >> 32)
                };
                var want = Bits(Math.ScaleB(Dbl(a), scale));
                var got = Soft.ScaleB(a, scale);
                if (!SameNoCount(want, got) && localBad++ == 0)
                    localFirst = $"a=0x{a:X16} n={scale} want=0x{want:X16} got=0x{got:X16}";
            }

            lock (gate)
                slot.Merge(localBad, localFirst);
        });
        return slot.Done("ScaleB", count);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static (SoftDoubleBitProof.Outcome Classification, SoftDoubleBitProof.Outcome Comparisons, SoftDoubleBitProof.Outcome ExponentExtraction) RunFusedClassCmpExpFast(long count, int seed, int parallelism)
    {
        var clsSlot = new BitSlot();
        var cmpSlot = new BitSlot();
        var expSlot = new BitSlot();
        var gate = new Lock();
        var edge = Edge;
        var edgeLen = (ulong)edge.Length;
        var chunks = (int)((count + ChunkSize - 1) / ChunkSize);
        Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = parallelism }, chunk =>
        {
            var r = new SplitMix64(unchecked(((ulong)(uint)seed * 0x9E37_79B9_7F4A_7C15UL) ^ ((ulong)(uint)chunk * 0xBF58_476D_1CE4_E5B9UL) ^ 0x1F83_D9AB_FB41_BD6BUL));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long clsBad = 0, cmpBad = 0, expBad = 0;
            string? clsFirst = null, cmpFirst = null, expFirst = null;
            for (long i = 0; i < n; i++)
            {
                var mWord = r.NextU64();
                var a = (mWord & 3UL) == 0UL ? edge[(int)((((mWord >> 2) & 0xFFFFUL) * edgeLen) >> 16)] : PatternAnyClassFast(ref r);
                var bPat = PatternAnyClassFast(ref r);
                ulong bCmp;
                if ((((mWord >> 18) & 0xFFFFUL) * 3UL) >> 16 == 0UL)
                    bCmp = a;
                else if (((mWord >> 34) & 3UL) == 0UL)
                    bCmp = edge[(int)(((mWord >> 54) * edgeLen) >> 10)];
                else if ((((mWord >> 36) & 0xFFFFUL) * 3UL) >> 16 == 0UL)
                    bCmp = a ^ ((mWord >> 52) & 3UL);
                else
                    bCmp = bPat;

                var x = Dbl(a);
                var xNan = double.IsNaN(x);

                if (Soft.IsFinite(a) != double.IsFinite(x) || Soft.IsNaN(a) != xNan || Soft.IsInfinity(a) != double.IsInfinity(x)
                    || Soft.IsSubnormal(a) != double.IsSubnormal(x) || Soft.IsZero(a) != (x == 0.0))
                {
                    if (clsBad++ == 0)
                        clsFirst = $"classes a=0x{a:X16}";
                }
                else if (!SameNoCount(Bits(-x), Soft.Neg(a)) || !SameNoCount(Bits(Math.Abs(x)), Soft.Abs(a))
                    || !SameNoCount(Bits(Math.CopySign(x, Dbl(bPat))), Soft.CopySign(a, bPat)))
                {
                    if (clsBad++ == 0)
                        clsFirst = $"neg/abs/copysign a=0x{a:X16} b=0x{bPat:X16}";
                }

                var y = Dbl(bCmp);
                var yNan = double.IsNaN(y);
                if (Soft.Equal(a, bCmp) != (x == y) || Soft.Less(a, bCmp) != (x < y) || Soft.LessEqual(a, bCmp) != (x <= y) || Soft.Unordered(a, bCmp) != (xNan || yNan))
                {
                    if (cmpBad++ == 0)
                        cmpFirst = $"a=0x{a:X16} b=0x{bCmp:X16}";
                }
                else if (!xNan && !yNan)
                {
                    var ka = Soft.TotalOrderKey(a);
                    var kb = Soft.TotalOrderKey(bCmp);
                    var bothZero = x == 0.0 && y == 0.0;
                    var expected = bothZero ? (a == bCmp ? 0 : (a > bCmp ? -1 : 1)) : (x < y ? -1 : (x > y ? 1 : 0));
                    var cmpKey = ka < kb ? -1 : (ka > kb ? 1 : 0);
                    if (cmpKey != expected && cmpBad++ == 0)
                        cmpFirst = $"key a=0x{a:X16} b=0x{bCmp:X16} ka={ka} kb={kb}";
                }
                else if (xNan && !yNan)
                {
                    var ka = Soft.TotalOrderKey(a);
                    var kb = Soft.TotalOrderKey(bCmp);
                    var expected = (a >> 63) == 0UL ? 1 : -1;
                    var cmpKey = ka < kb ? -1 : (ka > kb ? 1 : 0);
                    if (cmpKey != expected && cmpBad++ == 0)
                        cmpFirst = $"nan key a=0x{a:X16} b=0x{bCmp:X16}";
                }

                var wantLog = Math.ILogB(x);
                var gotLog = Soft.ILogB(a);
                var gotMantissa = Soft.FrExp(a, out var gotExponent);
                if (wantLog != gotLog)
                {
                    if (expBad++ == 0)
                        expFirst = $"ilogb a=0x{a:X16} want={wantLog} got={gotLog}";
                }
                else if (xNan)
                {
                    if ((gotMantissa != Soft.CanonicalNaN || gotExponent != 0) && expBad++ == 0)
                        expFirst = $"frexp nan a=0x{a:X16}";
                }
                else if (x == 0.0 || double.IsInfinity(x))
                {
                    if ((gotMantissa != a || gotExponent != 0) && expBad++ == 0)
                        expFirst = $"frexp zero/inf a=0x{a:X16}";
                }
                else
                {
                    var wantExponent = wantLog + 1;
                    var wantMantissa = Bits(Math.ScaleB(x, -wantExponent));
                    if ((gotMantissa != wantMantissa || gotExponent != wantExponent) && expBad++ == 0)
                        expFirst = $"frexp a=0x{a:X16} want=0x{wantMantissa:X16}*2^{wantExponent} got=0x{gotMantissa:X16}*2^{gotExponent}";
                }
            }

            lock (gate)
            {
                clsSlot.Merge(clsBad, clsFirst);
                cmpSlot.Merge(cmpBad, cmpFirst);
                expSlot.Merge(expBad, expFirst);
            }
        });

        return (
            clsSlot.Done("IsFinite+IsNaN+IsInfinity+IsSubnormal+IsZero+Neg+Abs+CopySign", count),
            cmpSlot.Done("Equal+Less+LessEqual+Unordered+TotalOrderKey", count),
            expSlot.Done("ILogB+FrExp", count));
    }
#pragma warning restore MA0051
}
