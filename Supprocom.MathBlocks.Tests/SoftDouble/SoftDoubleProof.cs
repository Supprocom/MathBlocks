using Soft = MathBlockSoftDouble;

namespace Supprocom.MathBlocks.Tests;

/// <summary>The oracle and the stratified generators of the soft-double proof; the hardware double of the machine is the reference.</summary>
internal static class SoftDoubleProof
{
    /// <summary>One proven candidate of one operation.</summary>
    internal enum Op
    {
        Add, Sub, Mul, MulWords, Div, DivNewton, Sqrt, SqrtNewton, Fma, FmaWords,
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

    internal static ulong SoftValue(Op op, ulong a, ulong b, ulong c) => op switch
    {
        Op.Add => Soft.Add(a, b),
        Op.Sub => Soft.Sub(a, b),
        Op.Mul => Soft.Mul(a, b),
        Op.MulWords => Soft.MulWords(a, b),
        Op.Div => Soft.Div(a, b),
        Op.DivNewton => Soft.DivNewton(a, b),
        Op.Sqrt => Soft.Sqrt(a),
        Op.SqrtNewton => Soft.SqrtNewton(a),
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
            Op.Mul or Op.MulWords => Bits(x * y),
            Op.Div or Op.DivNewton => Bits(x / y),
            Op.Sqrt or Op.SqrtNewton => Bits(Math.Sqrt(x)),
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
        Op.Sqrt or Op.SqrtNewton or Op.Floor or Op.Ceiling or Op.Truncate or Op.RoundHalfEven or Op.RoundHalfAway or Op.Neg or Op.Abs => 1,
        Op.Fma or Op.FmaWords => 3,
        _ => 2
    };

    // The operands of one random case: the second one is built from the first in the interesting ways (close, exact quotient, exact square, halfway).
    private static void Operands(Op op, Random r, out ulong a, out ulong b, out ulong c)
    {
        int ca = r.Next(ClassCount), cb = r.Next(3) == 0 ? ca : r.Next(ClassCount), cc = r.Next(ClassCount);
        a = Pattern(r, ca);
        b = Pattern(r, cb);
        c = Pattern(r, cc);
        var mode = r.Next(10);
        switch (op)
        {
            case Op.Add or Op.Sub:
                if (mode == 0)
                    b = (a & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) + r.Next(-3, 4), 0, 0x7FE) << 52) ^ (r.Next(2) == 0 ? 0UL : 1UL << 63);
                else if (mode == 1)
                    b = a ^ (ulong)(r.NextInt64() & 0xFFFL);
                else if (mode == 2)
                    b = (b & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) + r.Next(-56, -50), 0, 0x7FE) << 52);
                else if (mode == 3)
                    b = (b & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((a >> 52) & 0x7FF) - 53 + r.Next(-1, 3), 0, 0x7FE) << 52);
                break;
            case Op.Mul or Op.MulWords:
                if (mode == 0)
                    b = Bits(1.0 / Dbl(a)) ^ (ulong)(r.NextInt64() & 0x7L);
                else if (mode == 1)
                    b = (b & 0x800FFFFFFFFFFFFFUL) | ((ulong)(0x3FF + r.Next(-2, 2)) << 52);
                break;
            case Op.Div or Op.DivNewton:
                if (mode == 0 || mode == 1)
                    a = Bits(Dbl(b) * Dbl(Pattern(r, 6)));
                else if (mode == 2)
                    a = b ^ (ulong)(r.NextInt64() & 0x3L);
                else if (mode == 3)
                    b = Pattern(r, 6) & 0x800FFFFFFFFFFFFFUL | 0x3FF0000000000000UL;
                break;
            case Op.Sqrt or Op.SqrtNewton:
                if (mode == 0 || mode == 1)
                {
                    var q = Dbl(Pattern(r, 6));
                    a = Bits(q * q);
                }
                else if (mode == 2)
                {
                    var q = Dbl(Pattern(r, 6));
                    a = Bits(q * q) + (ulong)r.Next(-2, 3);
                }

                break;
            case Op.Fma or Op.FmaWords:
                var product = Dbl(a) * Dbl(b);
                if (mode == 0)
                    c = Bits(-product);
                else if (mode == 1)
                    c = Bits(-product) + (ulong)r.Next(-3, 4);
                else if (mode == 2)
                    c = (Bits(product) & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((Bits(product) >> 52) & 0x7FF) - r.Next(50, 130), 0, 0x7FE) << 52) | (c & 0xFFFFFFFFFFFFFUL);
                else if (mode == 3)
                    c = (c & 0x800FFFFFFFFFFFFFUL) | ((ulong)Math.Clamp((int)((Bits(product) >> 52) & 0x7FF) + r.Next(-2, 3), 0, 0x7FE) << 52);
                else if (mode == 4)
                    c = (c & 0x8000000000000000UL) | ((ulong)Math.Clamp((int)((Bits(product) >> 52) & 0x7FF) + r.Next(0, 110), 0, 0x7FE) << 52) | (c & 0xFFFFFFFFFFFFFUL);
                else if (mode == 5)
                    c = Bits(-Math.FusedMultiplyAdd(Dbl(a), Dbl(b), 0.0)) ^ (r.Next(2) == 0 ? 0UL : 1UL);
                break;
            default:
                break;
        }
    }

    private const int ChunkSize = 1 << 20;

    /// <summary>Compares one operation against the hardware over the edge list and <paramref name="count"/> stratified random cases.</summary>
    internal static Outcome RunArithmetic(Op op, long count, int seed, int parallelism)
    {
        long bad = 0, nanPayload = 0, total = 0;
        var first = string.Empty;
        var gate = new Lock();
        var arity = Arity(op);

        void Check(ulong a, ulong b, ulong c, ref long localBad, ref long localNan, ref string? localFirst)
        {
            var want = HardValue(op, a, b, c);
            var got = SoftValue(op, a, b, c);
            if (!Same(want, got, ref localNan) && localBad++ == 0)
                localFirst = $"a=0x{a:X16} b=0x{b:X16} c=0x{c:X16} want=0x{want:X16} got=0x{got:X16}";
        }

        // The edge lists: every pair (and, for fma, every triple over a thinned list).
        {
            long localBad = 0, localNan = 0;
            string? localFirst = null;
            long edgeCount = 0;
            if (arity == 1)
            {
                foreach (var a in Edge)
                {
                    Check(a, 0, 0, ref localBad, ref localNan, ref localFirst);
                    edgeCount++;
                }
            }
            else if (arity == 2)
            {
                foreach (var a in Edge)
                    foreach (var b in Edge)
                    {
                        Check(a, b, 0, ref localBad, ref localNan, ref localFirst);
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
                            Check(a, b, c, ref localBad, ref localNan, ref localFirst);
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
            var r = new Random(unchecked((seed * 7919) + (chunk * 104729) + (int)op));
            var n = Math.Min(ChunkSize, count - ((long)chunk * ChunkSize));
            long localBad = 0, localNan = 0;
            string? localFirst = null;
            for (long i = 0; i < n; i++)
            {
                Operands(op, r, out var a, out var b, out var c);
                Check(a, b, c, ref localBad, ref localNan, ref localFirst);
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
}
