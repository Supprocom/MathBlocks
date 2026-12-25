using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The proofs of the bit-level functions: a candidate against the bit-level reference, over every bit pattern of a single-precision unary function, and over the
/// class matrix, patterns of every class and random pairs for the rest. A function's reference is its MathBlockBits32 or MathBlockBits64 version, proven separately
/// against the original MathBlockPrimitives and the base library.
/// </summary>
internal static class MathBlockBitsSweeps
{
    private const int Chunk = 1 << 20;

    private static readonly uint[] Edges32 = BuildEdges32();
    private static readonly ulong[] Edges64 = BuildEdges64();
    private static readonly int[] ScaleEdges = BuildScaleEdges();
    private static readonly int[] FullScaleExponents32 = [-1, 1, -23, -24, -126, -127, -149, 127];

    private static readonly Lazy<Dictionary<string, MathBlockBitsProof>> CachedFullProofs = new(BuildFullGroupProofs);

    /// <summary>Gets the single-precision edge patterns: zeros, subnormals, the neighbours of every power of two, halves, integers around 2^23 and 2^24, infinities and NaNs of both signs.</summary>
    internal static IReadOnlyList<uint> SingleEdges => Edges32;

    /// <summary>Gets the double-precision edge patterns.</summary>
    internal static IReadOnlyList<ulong> DoubleEdges => Edges64;

    /// <summary>Gets the pre-grouped single-pass full proof for a case name when available.</summary>
    internal static bool TryGetFullGroupProof(string name, out MathBlockBitsProof proof) =>
        CachedFullProofs.Value.TryGetValue(name, out proof!);

    private readonly struct UnusedOp32 : MathBlockBitsCandidates.IOp32
    {
        public static uint Apply(uint a, uint b) => 0u;
    }

    private readonly struct UnusedOp64 : MathBlockBitsCandidates.IOp64
    {
        public static ulong Apply(ulong a, ulong b) => 0ul;
    }

    private static uint[] BuildEdges32()
    {
        var set = new SortedSet<uint>();
        for (var exponent = 0u; exponent <= 255u; exponent++)
        {
            var baseBits = exponent << 23;
            foreach (var delta in new[] { 0u, 1u, 2u, 0x3f_ffffu, 0x40_0000u, 0x40_0001u, 0x7f_fffeu, 0x7f_ffffu })
                set.Add(baseBits | delta);
        }

        foreach (var value in new[]
                 {
                     0.5f, 1.5f, 2.5f, 3.5f, 0.25f, 0.75f, 100.5f, 8_388_607.5f, 8_388_607f, 8_388_608f, 8_388_609f, 16_777_215f, 16_777_216f, 16_777_218f,
                     1e-30f, 123.456f, 3.1415927f, 1e10f, float.MaxValue, float.Epsilon, 1.17549435e-38f, 1.17549421e-38f, 0.1f, 0.9f, 0.49999997f, 0.50000006f
                 })
        {
            set.Add(BitConverter.SingleToUInt32Bits(value));
        }

        foreach (var bits in new[] { 0x7f80_0001u, 0x7fa0_0000u, 0x7fc0_0000u, 0x7fc0_0001u, 0x7fff_ffffu, 0x7f80_ffffu, 0x7fe0_1234u })
            set.Add(bits);
        var result = new List<uint>();
        foreach (var bits in set)
        {
            result.Add(bits);
            result.Add(bits | 0x8000_0000u);
        }

        return [.. result.Distinct().Order()];
    }

    private static ulong[] BuildEdges64()
    {
        var set = new SortedSet<ulong>();
        for (var exponent = 0ul; exponent <= 2047ul; exponent++)
        {
            var baseBits = exponent << 52;
            foreach (var delta in new[] { 0ul, 1ul, 2ul, 0x7_ffff_ffff_fffful, 0x8_0000_0000_0000ul, 0x8_0000_0000_0001ul, 0xf_ffff_ffff_fffeul, 0xf_ffff_ffff_fffful })
                set.Add(baseBits | delta);
        }

        foreach (var value in new[]
                 {
                     0.5, 1.5, 2.5, 3.5, 0.25, 0.75, 100.5, 4_503_599_627_370_495.5, 4_503_599_627_370_495.0, 4_503_599_627_370_496.0, 4_503_599_627_370_497.0,
                     9_007_199_254_740_991.0, 9_007_199_254_740_992.0, 9_007_199_254_740_994.0, 2_251_799_813_685_247.5, 2_251_799_813_685_248.5, 1e-300, 123.456,
                     Math.PI, 1e200, double.MaxValue, double.Epsilon, 2.2250738585072014e-308, 2.225073858507201e-308, 0.1, 0.9, 0.49999999999999994, 0.5000000000000001
                 })
        {
            set.Add(BitConverter.DoubleToUInt64Bits(value));
        }

        foreach (var bits in new[] { 0x7ff0_0000_0000_0001ul, 0x7ff4_0000_0000_0000ul, 0x7ff8_0000_0000_0000ul, 0x7ff8_0000_0000_0001ul, 0x7fff_ffff_ffff_fffful, 0x7ff0_0000_ffff_fffful })
            set.Add(bits);
        var result = new List<ulong>();
        foreach (var bits in set)
        {
            result.Add(bits);
            result.Add(bits | 0x8000_0000_0000_0000ul);
        }

        return [.. result.Distinct().Order()];
    }

    private static int[] BuildScaleEdges()
    {
        var list = new List<int>();
        for (var n = -2_300; n <= 2_300; n++)
            list.Add(n);
        list.AddRange([int.MinValue, int.MinValue + 1, -1_000_000, -65_536, -32_769, 32_768, 65_536, 1_000_000, int.MaxValue - 1, int.MaxValue]);
        return [.. list.Distinct()];
    }

    private sealed class Tally
    {
        private long inputs;
        private long mismatches;
        private long nanOnly;
        private string first = string.Empty;

        public void Add(long inputCount, long mismatchCount, long nanCount, string? firstMismatch)
        {
            Interlocked.Add(ref inputs, inputCount);
            Interlocked.Add(ref mismatches, mismatchCount);
            Interlocked.Add(ref nanOnly, nanCount);
            if (firstMismatch is not null)
                Interlocked.CompareExchange(ref first, firstMismatch, string.Empty);
        }

        public MathBlockBitsProof Done() => new(inputs, mismatches, nanOnly, first);
    }

    private static bool IsNaN32(uint bits) => (bits & 0x7fff_ffffu) > 0x7f80_0000u;

    private static bool IsNaN64(ulong bits) => (bits & 0x7fff_ffff_ffff_fffful) > 0x7ff0_0000_0000_0000ul;

    private static string Describe32(string what, uint a, uint b, uint reference, uint candidate) =>
        $"{what}: a={a:x8} b={b:x8} reference={reference:x8} candidate={candidate:x8}";

    private static string Describe64(string what, ulong a, ulong b, ulong reference, ulong candidate) =>
        $"{what}: a={a:x16} b={b:x16} reference={reference:x16} candidate={candidate:x16}";

    private static uint Partner32(uint a, ulong random) => (random >> 62) switch
    {
        0ul or 1ul => (uint)random,
        2ul => a ^ (1u << (int)((random >> 32) & 31ul)),
        _ => Edges32[(int)((random >> 20) % (ulong)Edges32.Length)]
    };

    private static ulong Partner64(ulong a, ulong random) => (random >> 62) switch
    {
        0ul or 1ul => MathBlockBitsSweep.Pattern64(random),
        2ul => a ^ (1ul << (int)((random >> 32) & 63ul)),
        _ => Edges64[(int)((random >> 20) % (ulong)Edges64.Length)]
    };

    private static void CheckPair32(
        uint a,
        uint b,
        uint reference,
        uint candidate,
        bool floatResult,
        ref long mismatches,
        ref long nan,
        ref string? first)
    {
        if (reference == candidate)
            return;
        mismatches++;
        if (floatResult && IsNaN32(reference) && IsNaN32(candidate))
            nan++;
        first ??= Describe32("mismatch", a, b, reference, candidate);
    }

    private static void CheckPair64(
        ulong a,
        ulong b,
        ulong reference,
        ulong candidate,
        bool floatResult,
        ref long mismatches,
        ref long nan,
        ref string? first)
    {
        if (reference == candidate)
            return;
        mismatches++;
        if (floatResult && IsNaN64(reference) && IsNaN64(candidate))
            nan++;
        first ??= Describe64("mismatch", a, b, reference, candidate);
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void RecordMismatch32(
        uint a,
        uint b,
        uint reference,
        uint c1,
        uint c2,
        uint c3,
        uint c4,
        int candidateCount,
        bool floatResult,
        ref long m1, ref long n1, ref string? f1,
        ref long m2, ref long n2, ref string? f2,
        ref long m3, ref long n3, ref string? f3,
        ref long m4, ref long n4, ref string? f4)
    {
        CheckPair32(a, b, reference, c1, floatResult, ref m1, ref n1, ref f1);
        if (candidateCount >= 2)
            CheckPair32(a, b, reference, c2, floatResult, ref m2, ref n2, ref f2);
        if (candidateCount >= 3)
            CheckPair32(a, b, reference, c3, floatResult, ref m3, ref n3, ref f3);
        if (candidateCount >= 4)
            CheckPair32(a, b, reference, c4, floatResult, ref m4, ref n4, ref f4);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalOne32<TReference, TC1, TC2, TC3, TC4>(
        uint a,
        uint b,
        int candidateCount,
        bool floatResult,
        ref long m1, ref long n1, ref string? f1,
        ref long m2, ref long n2, ref string? f2,
        ref long m3, ref long n3, ref string? f3,
        ref long m4, ref long n4, ref string? f4)
        where TReference : MathBlockBitsCandidates.IOp32
        where TC1 : MathBlockBitsCandidates.IOp32
        where TC2 : MathBlockBitsCandidates.IOp32
        where TC3 : MathBlockBitsCandidates.IOp32
        where TC4 : MathBlockBitsCandidates.IOp32
    {
        var reference = TReference.Apply(a, b);
        var c1 = TC1.Apply(a, b);
        var diff = reference ^ c1;
        uint c2 = 0u, c3 = 0u, c4 = 0u;
        if (typeof(TC2) != typeof(UnusedOp32))
        {
            c2 = TC2.Apply(a, b);
            diff |= reference ^ c2;
        }
        if (typeof(TC3) != typeof(UnusedOp32))
        {
            c3 = TC3.Apply(a, b);
            diff |= reference ^ c3;
        }
        if (typeof(TC4) != typeof(UnusedOp32))
        {
            c4 = TC4.Apply(a, b);
            diff |= reference ^ c4;
        }
        if (diff != 0u)
        {
            RecordMismatch32(
                a, b, reference, c1, c2, c3, c4, candidateCount, floatResult,
                ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
        }
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void RecordMismatch64(
        ulong a,
        ulong b,
        ulong reference,
        ulong c1,
        ulong c2,
        ulong c3,
        ulong c4,
        int candidateCount,
        bool floatResult,
        ref long m1, ref long n1, ref string? f1,
        ref long m2, ref long n2, ref string? f2,
        ref long m3, ref long n3, ref string? f3,
        ref long m4, ref long n4, ref string? f4)
    {
        CheckPair64(a, b, reference, c1, floatResult, ref m1, ref n1, ref f1);
        if (candidateCount >= 2)
            CheckPair64(a, b, reference, c2, floatResult, ref m2, ref n2, ref f2);
        if (candidateCount >= 3)
            CheckPair64(a, b, reference, c3, floatResult, ref m3, ref n3, ref f3);
        if (candidateCount >= 4)
            CheckPair64(a, b, reference, c4, floatResult, ref m4, ref n4, ref f4);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalOne64<TReference, TC1, TC2, TC3, TC4>(
        ulong a,
        ulong b,
        int candidateCount,
        bool floatResult,
        ref long m1, ref long n1, ref string? f1,
        ref long m2, ref long n2, ref string? f2,
        ref long m3, ref long n3, ref string? f3,
        ref long m4, ref long n4, ref string? f4)
        where TReference : MathBlockBitsCandidates.IOp64
        where TC1 : MathBlockBitsCandidates.IOp64
        where TC2 : MathBlockBitsCandidates.IOp64
        where TC3 : MathBlockBitsCandidates.IOp64
        where TC4 : MathBlockBitsCandidates.IOp64
    {
        var reference = TReference.Apply(a, b);
        var c1 = TC1.Apply(a, b);
        var diff = reference ^ c1;
        ulong c2 = 0ul, c3 = 0ul, c4 = 0ul;
        if (typeof(TC2) != typeof(UnusedOp64))
        {
            c2 = TC2.Apply(a, b);
            diff |= reference ^ c2;
        }
        if (typeof(TC3) != typeof(UnusedOp64))
        {
            c3 = TC3.Apply(a, b);
            diff |= reference ^ c3;
        }
        if (typeof(TC4) != typeof(UnusedOp64))
        {
            c4 = TC4.Apply(a, b);
            diff |= reference ^ c4;
        }
        if (diff != 0ul)
        {
            RecordMismatch64(
                a, b, reference, c1, c2, c3, c4, candidateCount, floatResult,
                ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
        }
    }

#pragma warning disable MA0051 // Batched multi-candidate sweep keeps one reference evaluation per input
    private static MathBlockBitsProof[] ProveGroup32<TReference, TC1, TC2, TC3, TC4>(
        int candidateCount,
        MathBlockBitsMode mode,
        MathBlockBitsKind kind,
        MathBlockBitsResult result)
        where TReference : MathBlockBitsCandidates.IOp32
        where TC1 : MathBlockBitsCandidates.IOp32
        where TC2 : MathBlockBitsCandidates.IOp32
        where TC3 : MathBlockBitsCandidates.IOp32
        where TC4 : MathBlockBitsCandidates.IOp32
    {
        var tallies = new Tally[candidateCount];
        for (var i = 0; i < candidateCount; i++)
            tallies[i] = new Tally();
        var full = mode == MathBlockBitsMode.Full;
        var floatResult = result == MathBlockBitsResult.Float;
        var edges = Edges32;
        var options = new ParallelOptions { MaxDegreeOfParallelism = Environment.ProcessorCount };

        void Flush(
            long count,
            long m1, long n1, string? f1,
            long m2, long n2, string? f2,
            long m3, long n3, string? f3,
            long m4, long n4, string? f4)
        {
            tallies[0].Add(count, m1, n1, f1);
            if (candidateCount >= 2)
                tallies[1].Add(count, m2, n2, f2);
            if (candidateCount >= 3)
                tallies[2].Add(count, m3, n3, f3);
            if (candidateCount >= 4)
                tallies[3].Add(count, m4, n4, f4);
        }

        switch (kind)
        {
            case MathBlockBitsKind.Unary:
                {
                    long m1 = 0, n1 = 0, m2 = 0, n2 = 0, m3 = 0, n3 = 0, m4 = 0, n4 = 0;
                    string? f1 = null, f2 = null, f3 = null, f4 = null;
                    for (var i = 0; i < edges.Length; i++)
                        EvalOne32<TReference, TC1, TC2, TC3, TC4>(edges[i], 0u, candidateCount, floatResult, ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
                    Flush(edges.Length, m1, n1, f1, m2, n2, f2, m3, n3, f3, m4, n4, f4);

                    var count = full ? 1L << 32 : 1L << 20;
                    var chunks = (int)((count + Chunk - 1) / Chunk);
                    _ = Parallel.For(0, chunks, options, chunk =>
                    {
                        long cm1 = 0, cn1 = 0, cm2 = 0, cn2 = 0, cm3 = 0, cn3 = 0, cm4 = 0, cn4 = 0;
                        string? cf1 = null, cf2 = null, cf3 = null, cf4 = null;
                        var from = (long)chunk * Chunk;
                        var to = Math.Min(count, from + Chunk);
                        if (full)
                        {
                            for (var index = from; index < to; index++)
                                EvalOne32<TReference, TC1, TC2, TC3, TC4>((uint)index, 0u, candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                        }
                        else
                        {
                            for (var index = from; index < to; index++)
                                EvalOne32<TReference, TC1, TC2, TC3, TC4>((uint)((ulong)index * 0x9e37_79b1ul), 0u, candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                        }
                        Flush(to - from, cm1, cn1, cf1, cm2, cn2, cf2, cm3, cn3, cf3, cm4, cn4, cf4);
                    });
                    break;
                }
            case MathBlockBitsKind.Binary:
                {
                    long m1 = 0, n1 = 0, m2 = 0, n2 = 0, m3 = 0, n3 = 0, m4 = 0, n4 = 0;
                    string? f1 = null, f2 = null, f3 = null, f4 = null;
                    for (var i = 0; i < edges.Length; i++)
                    {
                        var a = edges[i];
                        for (var j = 0; j < edges.Length; j++)
                            EvalOne32<TReference, TC1, TC2, TC3, TC4>(a, edges[j], candidateCount, floatResult, ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
                    }
                    Flush((long)edges.Length * edges.Length, m1, n1, f1, m2, n2, f2, m3, n3, f3, m4, n4, f4);

                    var count = full ? 100_000_000L : 1_000_000L;
                    var chunks = (int)((count + Chunk - 1) / Chunk);
                    _ = Parallel.For(0, chunks, options, chunk =>
                    {
                        long cm1 = 0, cn1 = 0, cm2 = 0, cn2 = 0, cm3 = 0, cn3 = 0, cm4 = 0, cn4 = 0;
                        string? cf1 = null, cf2 = null, cf3 = null, cf4 = null;
                        var from = (long)chunk * Chunk;
                        var to = Math.Min(count, from + Chunk);
                        for (var index = from; index < to; index++)
                        {
                            var random = MathBlockBitsSweep.Split((ulong)index + 0x51ed_270bul);
                            var a = (uint)(random >> 20) ^ (uint)(random << 3);
                            var b = Partner32(a, MathBlockBitsSweep.Split(random));
                            EvalOne32<TReference, TC1, TC2, TC3, TC4>(a, b, candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                        }
                        Flush(to - from, cm1, cn1, cf1, cm2, cn2, cf2, cm3, cn3, cf3, cm4, cn4, cf4);
                    });
                    break;
                }
            default:
                {
                    long m1 = 0, n1 = 0, m2 = 0, n2 = 0, m3 = 0, n3 = 0, m4 = 0, n4 = 0;
                    string? f1 = null, f2 = null, f3 = null, f4 = null;
                    for (var i = 0; i < edges.Length; i++)
                    {
                        var a = edges[i];
                        for (var j = 0; j < ScaleEdges.Length; j++)
                            EvalOne32<TReference, TC1, TC2, TC3, TC4>(a, (uint)ScaleEdges[j], candidateCount, floatResult, ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
                    }
                    Flush((long)edges.Length * ScaleEdges.Length, m1, n1, f1, m2, n2, f2, m3, n3, f3, m4, n4, f4);

                    var count = full ? 100_000_000L : 1_000_000L;
                    var chunks = (int)((count + Chunk - 1) / Chunk);
                    _ = Parallel.For(0, chunks, options, chunk =>
                    {
                        long cm1 = 0, cn1 = 0, cm2 = 0, cn2 = 0, cm3 = 0, cn3 = 0, cm4 = 0, cn4 = 0;
                        string? cf1 = null, cf2 = null, cf3 = null, cf4 = null;
                        var from = (long)chunk * Chunk;
                        var to = Math.Min(count, from + Chunk);
                        for (var index = from; index < to; index++)
                        {
                            var random = MathBlockBitsSweep.Split((ulong)index + 0x7a3b_91c5ul);
                            var n = (random >> 60) == 0ul ? (int)(random >> 8) : (int)((random >> 8) % 701ul) - 350;
                            EvalOne32<TReference, TC1, TC2, TC3, TC4>((uint)random, (uint)n, candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                        }
                        Flush(to - from, cm1, cn1, cf1, cm2, cn2, cf2, cm3, cn3, cf3, cm4, cn4, cf4);
                    });

                    if (full)
                    {
                        const long fullCount = 1L << 32;
                        const int fullChunks = (int)(fullCount / Chunk);
                        var exps = FullScaleExponents32;
                        _ = Parallel.For(0, fullChunks, options, chunk =>
                        {
                            long cm1 = 0, cn1 = 0, cm2 = 0, cn2 = 0, cm3 = 0, cn3 = 0, cm4 = 0, cn4 = 0;
                            string? cf1 = null, cf2 = null, cf3 = null, cf4 = null;
                            var from = (long)chunk * Chunk;
                            var to = from + Chunk;
                            for (var index = from; index < to; index++)
                            {
                                var a = (uint)index;
                                for (var e = 0; e < exps.Length; e++)
                                    EvalOne32<TReference, TC1, TC2, TC3, TC4>(a, (uint)exps[e], candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                            }
                            Flush((long)Chunk * exps.Length, cm1, cn1, cf1, cm2, cn2, cf2, cm3, cn3, cf3, cm4, cn4, cf4);
                        });
                    }
                    break;
                }
        }

        var proofs = new MathBlockBitsProof[candidateCount];
        for (var i = 0; i < candidateCount; i++)
            proofs[i] = tallies[i].Done();
        return proofs;
    }

    private static MathBlockBitsProof[] ProveGroup64<TReference, TC1, TC2, TC3, TC4>(
        int candidateCount,
        MathBlockBitsMode mode,
        MathBlockBitsKind kind,
        MathBlockBitsResult result)
        where TReference : MathBlockBitsCandidates.IOp64
        where TC1 : MathBlockBitsCandidates.IOp64
        where TC2 : MathBlockBitsCandidates.IOp64
        where TC3 : MathBlockBitsCandidates.IOp64
        where TC4 : MathBlockBitsCandidates.IOp64
    {
        var tallies = new Tally[candidateCount];
        for (var i = 0; i < candidateCount; i++)
            tallies[i] = new Tally();
        var full = mode == MathBlockBitsMode.Full;
        var floatResult = result == MathBlockBitsResult.Float;
        var edges = Edges64;
        var count = full ? 100_000_000L : 1_000_000L;
        var chunks = (int)((count + Chunk - 1) / Chunk);
        var options = new ParallelOptions { MaxDegreeOfParallelism = Environment.ProcessorCount };

        void Flush(
            long batch,
            long m1, long n1, string? f1,
            long m2, long n2, string? f2,
            long m3, long n3, string? f3,
            long m4, long n4, string? f4)
        {
            tallies[0].Add(batch, m1, n1, f1);
            if (candidateCount >= 2)
                tallies[1].Add(batch, m2, n2, f2);
            if (candidateCount >= 3)
                tallies[2].Add(batch, m3, n3, f3);
            if (candidateCount >= 4)
                tallies[3].Add(batch, m4, n4, f4);
        }

        switch (kind)
        {
            case MathBlockBitsKind.Unary:
                {
                    long m1 = 0, n1 = 0, m2 = 0, n2 = 0, m3 = 0, n3 = 0, m4 = 0, n4 = 0;
                    string? f1 = null, f2 = null, f3 = null, f4 = null;
                    for (var i = 0; i < edges.Length; i++)
                        EvalOne64<TReference, TC1, TC2, TC3, TC4>(edges[i], 0ul, candidateCount, floatResult, ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
                    Flush(edges.Length, m1, n1, f1, m2, n2, f2, m3, n3, f3, m4, n4, f4);

                    _ = Parallel.For(0, chunks, options, chunk =>
                    {
                        long cm1 = 0, cn1 = 0, cm2 = 0, cn2 = 0, cm3 = 0, cn3 = 0, cm4 = 0, cn4 = 0;
                        string? cf1 = null, cf2 = null, cf3 = null, cf4 = null;
                        var from = (long)chunk * Chunk;
                        var to = Math.Min(count, from + Chunk);
                        for (var index = from; index < to; index++)
                            EvalOne64<TReference, TC1, TC2, TC3, TC4>(MathBlockBitsSweep.Pattern64((ulong)index), 0ul, candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                        Flush(to - from, cm1, cn1, cf1, cm2, cn2, cf2, cm3, cn3, cf3, cm4, cn4, cf4);
                    });
                    break;
                }
            case MathBlockBitsKind.Binary:
                {
                    var matrix = edges.Where((_, position) => position % 29 == 0).ToArray();
                    long m1 = 0, n1 = 0, m2 = 0, n2 = 0, m3 = 0, n3 = 0, m4 = 0, n4 = 0;
                    string? f1 = null, f2 = null, f3 = null, f4 = null;
                    for (var i = 0; i < matrix.Length; i++)
                    {
                        var a = matrix[i];
                        for (var j = 0; j < matrix.Length; j++)
                            EvalOne64<TReference, TC1, TC2, TC3, TC4>(a, matrix[j], candidateCount, floatResult, ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
                    }
                    Flush((long)matrix.Length * matrix.Length, m1, n1, f1, m2, n2, f2, m3, n3, f3, m4, n4, f4);

                    _ = Parallel.For(0, chunks, options, chunk =>
                    {
                        long cm1 = 0, cn1 = 0, cm2 = 0, cn2 = 0, cm3 = 0, cn3 = 0, cm4 = 0, cn4 = 0;
                        string? cf1 = null, cf2 = null, cf3 = null, cf4 = null;
                        var from = (long)chunk * Chunk;
                        var to = Math.Min(count, from + Chunk);
                        for (var index = from; index < to; index++)
                        {
                            var a = MathBlockBitsSweep.Pattern64((ulong)index);
                            var b = Partner64(a, MathBlockBitsSweep.Split((ulong)index + 0x1357_9bdful));
                            EvalOne64<TReference, TC1, TC2, TC3, TC4>(a, b, candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                        }
                        Flush(to - from, cm1, cn1, cf1, cm2, cn2, cf2, cm3, cn3, cf3, cm4, cn4, cf4);
                    });
                    break;
                }
            default:
                {
                    var scaleMatrix = edges.Where((_, position) => position % 13 == 0).ToArray();
                    long m1 = 0, n1 = 0, m2 = 0, n2 = 0, m3 = 0, n3 = 0, m4 = 0, n4 = 0;
                    string? f1 = null, f2 = null, f3 = null, f4 = null;
                    for (var i = 0; i < scaleMatrix.Length; i++)
                    {
                        var a = scaleMatrix[i];
                        for (var j = 0; j < ScaleEdges.Length; j++)
                            EvalOne64<TReference, TC1, TC2, TC3, TC4>(a, (ulong)(uint)ScaleEdges[j], candidateCount, floatResult, ref m1, ref n1, ref f1, ref m2, ref n2, ref f2, ref m3, ref n3, ref f3, ref m4, ref n4, ref f4);
                    }
                    Flush((long)scaleMatrix.Length * ScaleEdges.Length, m1, n1, f1, m2, n2, f2, m3, n3, f3, m4, n4, f4);

                    _ = Parallel.For(0, chunks, options, chunk =>
                    {
                        long cm1 = 0, cn1 = 0, cm2 = 0, cn2 = 0, cm3 = 0, cn3 = 0, cm4 = 0, cn4 = 0;
                        string? cf1 = null, cf2 = null, cf3 = null, cf4 = null;
                        var from = (long)chunk * Chunk;
                        var to = Math.Min(count, from + Chunk);
                        for (var index = from; index < to; index++)
                        {
                            var a = MathBlockBitsSweep.Pattern64((ulong)index);
                            var random = MathBlockBitsSweep.Split((ulong)index + 0x2468_ace0ul);
                            var n = (random >> 60) == 0ul ? (int)(random >> 8) : MathBlockBitsSweep.ScaleExponent64(random);
                            EvalOne64<TReference, TC1, TC2, TC3, TC4>(a, (ulong)(uint)n, candidateCount, floatResult, ref cm1, ref cn1, ref cf1, ref cm2, ref cn2, ref cf2, ref cm3, ref cn3, ref cf3, ref cm4, ref cn4, ref cf4);
                        }
                        Flush(to - from, cm1, cn1, cf1, cm2, cn2, cf2, cm3, cn3, cf3, cm4, cn4, cf4);
                    });
                    break;
                }
        }

        var proofs = new MathBlockBitsProof[candidateCount];
        for (var i = 0; i < candidateCount; i++)
            proofs[i] = tallies[i].Done();
        return proofs;
    }
#pragma warning restore MA0051

    private static Dictionary<string, MathBlockBitsProof> BuildFullGroupProofs()
    {
        var map = new Dictionary<string, MathBlockBitsProof>(StringComparer.Ordinal);
        void Record(string function, int bits, string[] names, MathBlockBitsProof[] proofs)
        {
            for (var i = 0; i < names.Length; i++)
                map[$"{function}/{bits}/{names[i]}"] = proofs[i];
        }

        const MathBlockBitsMode full = MathBlockBitsMode.Full;
        var sse = Sse41.IsSupported;

        Record("abs", 32, ["legacy", "hardware"],
            ProveGroup32<MathBlockBitsCandidates.Abs32Bits, MathBlockBitsCandidates.Abs32Legacy, MathBlockBitsCandidates.Abs32Hardware, UnusedOp32, UnusedOp32>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("copysign", 32, ["legacy", "hardware"],
            ProveGroup32<MathBlockBitsCandidates.Copysign32Bits, MathBlockBitsCandidates.Copysign32Legacy, MathBlockBitsCandidates.Copysign32Hardware, UnusedOp32, UnusedOp32>(2, full, MathBlockBitsKind.Binary, MathBlockBitsResult.Float));
        Record("min", 32, ["legacy", "hardware", "hybrid"],
            ProveGroup32<MathBlockBitsCandidates.Min32Bits, MathBlockBitsCandidates.Min32Legacy, MathBlockBitsCandidates.Min32Hardware, MathBlockBitsCandidates.Min32Hybrid, UnusedOp32>(3, full, MathBlockBitsKind.Binary, MathBlockBitsResult.Float));
        Record("max", 32, ["legacy", "hardware", "hybrid"],
            ProveGroup32<MathBlockBitsCandidates.Max32Bits, MathBlockBitsCandidates.Max32Legacy, MathBlockBitsCandidates.Max32Hardware, MathBlockBitsCandidates.Max32Hybrid, UnusedOp32>(3, full, MathBlockBitsKind.Binary, MathBlockBitsResult.Float));
        Record("trunc", 32, sse ? ["legacy", "hardware", "hybrid", "intrinsic"] : ["legacy", "hardware", "hybrid"],
            sse
                ? ProveGroup32<MathBlockBitsCandidates.Trunc32Bits, MathBlockBitsCandidates.Trunc32Legacy, MathBlockBitsCandidates.Trunc32Hardware, MathBlockBitsCandidates.Trunc32Hybrid, MathBlockBitsCandidates.Trunc32Intrinsic>(4, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup32<MathBlockBitsCandidates.Trunc32Bits, MathBlockBitsCandidates.Trunc32Legacy, MathBlockBitsCandidates.Trunc32Hardware, MathBlockBitsCandidates.Trunc32Hybrid, UnusedOp32>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("floor", 32, sse ? ["legacy", "hardware", "hybrid", "intrinsic"] : ["legacy", "hardware", "hybrid"],
            sse
                ? ProveGroup32<MathBlockBitsCandidates.Floor32Bits, MathBlockBitsCandidates.Floor32Legacy, MathBlockBitsCandidates.Floor32Hardware, MathBlockBitsCandidates.Floor32Hybrid, MathBlockBitsCandidates.Floor32Intrinsic>(4, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup32<MathBlockBitsCandidates.Floor32Bits, MathBlockBitsCandidates.Floor32Legacy, MathBlockBitsCandidates.Floor32Hardware, MathBlockBitsCandidates.Floor32Hybrid, UnusedOp32>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("ceil", 32, sse ? ["legacy", "hardware", "hybrid", "intrinsic"] : ["legacy", "hardware", "hybrid"],
            sse
                ? ProveGroup32<MathBlockBitsCandidates.Ceil32Bits, MathBlockBitsCandidates.Ceil32Legacy, MathBlockBitsCandidates.Ceil32Hardware, MathBlockBitsCandidates.Ceil32Hybrid, MathBlockBitsCandidates.Ceil32Intrinsic>(4, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup32<MathBlockBitsCandidates.Ceil32Bits, MathBlockBitsCandidates.Ceil32Legacy, MathBlockBitsCandidates.Ceil32Hardware, MathBlockBitsCandidates.Ceil32Hybrid, UnusedOp32>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("round", 32, sse ? ["legacy", "hardware", "hybrid", "intrinsic"] : ["legacy", "hardware", "hybrid"],
            sse
                ? ProveGroup32<MathBlockBitsCandidates.Round32Bits, MathBlockBitsCandidates.Round32Legacy, MathBlockBitsCandidates.Round32Hardware, MathBlockBitsCandidates.Round32Hybrid, MathBlockBitsCandidates.Round32Intrinsic>(4, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup32<MathBlockBitsCandidates.Round32Bits, MathBlockBitsCandidates.Round32Legacy, MathBlockBitsCandidates.Round32Hardware, MathBlockBitsCandidates.Round32Hybrid, UnusedOp32>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("ilogb", 32, ["legacy", "hardware"],
            ProveGroup32<MathBlockBitsCandidates.Ilogb32Bits, MathBlockBitsCandidates.Ilogb32Legacy, MathBlockBitsCandidates.Ilogb32Hardware, UnusedOp32, UnusedOp32>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Integer));
        Record("scaleb", 32, ["legacy", "hardware", "hybrid"],
            ProveGroup32<MathBlockBitsCandidates.Scaleb32Bits, MathBlockBitsCandidates.Scaleb32Legacy, MathBlockBitsCandidates.Scaleb32Hardware, MathBlockBitsCandidates.Scaleb32Hybrid, UnusedOp32>(3, full, MathBlockBitsKind.Scale, MathBlockBitsResult.Float));
        Record("isfinite", 32, ["legacy", "hardware"],
            ProveGroup32<MathBlockBitsCandidates.Isfinite32Bits, MathBlockBitsCandidates.Isfinite32Legacy, MathBlockBitsCandidates.Isfinite32Hardware, UnusedOp32, UnusedOp32>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Boolean));
        Record("isnan", 32, ["legacy", "hardware", "selfcompare"],
            ProveGroup32<MathBlockBitsCandidates.Isnan32Bits, MathBlockBitsCandidates.Isnan32Legacy, MathBlockBitsCandidates.Isnan32Hardware, MathBlockBitsCandidates.Isnan32Selfcompare, UnusedOp32>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Boolean));

        Record("min", 64, ["hardware", "hybrid"],
            ProveGroup64<MathBlockBitsCandidates.Min64Bits, MathBlockBitsCandidates.Min64Hardware, MathBlockBitsCandidates.Min64Hybrid, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Binary, MathBlockBitsResult.Float));
        Record("max", 64, ["hardware", "hybrid"],
            ProveGroup64<MathBlockBitsCandidates.Max64Bits, MathBlockBitsCandidates.Max64Hardware, MathBlockBitsCandidates.Max64Hybrid, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Binary, MathBlockBitsResult.Float));
        Record("trunc", 64, sse ? ["hardware", "hybrid", "intrinsic"] : ["hardware", "hybrid"],
            sse
                ? ProveGroup64<MathBlockBitsCandidates.Trunc64Bits, MathBlockBitsCandidates.Trunc64Hardware, MathBlockBitsCandidates.Trunc64Hybrid, MathBlockBitsCandidates.Trunc64Intrinsic, UnusedOp64>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup64<MathBlockBitsCandidates.Trunc64Bits, MathBlockBitsCandidates.Trunc64Hardware, MathBlockBitsCandidates.Trunc64Hybrid, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("floor", 64, sse ? ["hardware", "hybrid", "intrinsic"] : ["hardware", "hybrid"],
            sse
                ? ProveGroup64<MathBlockBitsCandidates.Floor64Bits, MathBlockBitsCandidates.Floor64Hardware, MathBlockBitsCandidates.Floor64Hybrid, MathBlockBitsCandidates.Floor64Intrinsic, UnusedOp64>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup64<MathBlockBitsCandidates.Floor64Bits, MathBlockBitsCandidates.Floor64Hardware, MathBlockBitsCandidates.Floor64Hybrid, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("ceil", 64, sse ? ["hardware", "hybrid", "intrinsic"] : ["hardware", "hybrid"],
            sse
                ? ProveGroup64<MathBlockBitsCandidates.Ceil64Bits, MathBlockBitsCandidates.Ceil64Hardware, MathBlockBitsCandidates.Ceil64Hybrid, MathBlockBitsCandidates.Ceil64Intrinsic, UnusedOp64>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup64<MathBlockBitsCandidates.Ceil64Bits, MathBlockBitsCandidates.Ceil64Hardware, MathBlockBitsCandidates.Ceil64Hybrid, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("round", 64, sse ? ["hardware", "hybrid", "intrinsic"] : ["hardware", "hybrid"],
            sse
                ? ProveGroup64<MathBlockBitsCandidates.Round64Bits, MathBlockBitsCandidates.Round64Hardware, MathBlockBitsCandidates.Round64Hybrid, MathBlockBitsCandidates.Round64Intrinsic, UnusedOp64>(3, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float)
                : ProveGroup64<MathBlockBitsCandidates.Round64Bits, MathBlockBitsCandidates.Round64Hardware, MathBlockBitsCandidates.Round64Hybrid, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Float));
        Record("scaleb", 64, ["hardware", "hybrid"],
            ProveGroup64<MathBlockBitsCandidates.Scaleb64Bits, MathBlockBitsCandidates.Scaleb64Hardware, MathBlockBitsCandidates.Scaleb64Hybrid, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Scale, MathBlockBitsResult.Float));
        Record("isnan", 64, ["hardware", "selfcompare"],
            ProveGroup64<MathBlockBitsCandidates.Isnan64Bits, MathBlockBitsCandidates.Isnan64Hardware, MathBlockBitsCandidates.Isnan64Selfcompare, UnusedOp64, UnusedOp64>(2, full, MathBlockBitsKind.Unary, MathBlockBitsResult.Boolean));

        return map;
    }

    /// <summary>Proves a single-precision candidate against the reference.</summary>
    internal static MathBlockBitsProof Prove32<TReference, TCandidate>(MathBlockBitsMode mode, MathBlockBitsKind kind, MathBlockBitsResult result)
        where TReference : MathBlockBitsCandidates.IOp32
        where TCandidate : MathBlockBitsCandidates.IOp32 =>
        ProveGroup32<TReference, TCandidate, UnusedOp32, UnusedOp32, UnusedOp32>(1, mode, kind, result)[0];

    /// <summary>Proves a double-precision candidate against the reference.</summary>
    internal static MathBlockBitsProof Prove64<TReference, TCandidate>(MathBlockBitsMode mode, MathBlockBitsKind kind, MathBlockBitsResult result)
        where TReference : MathBlockBitsCandidates.IOp64
        where TCandidate : MathBlockBitsCandidates.IOp64 =>
        ProveGroup64<TReference, TCandidate, UnusedOp64, UnusedOp64, UnusedOp64>(1, mode, kind, result)[0];

    /// <summary>
    /// The checksum a device kernel of the same function folds over operands from to from + count (the single-precision sweep's operands are the patterns themselves, the
    /// double-precision sweep's are MathBlockBitsSweep.Pattern64 of the index), with the second operand or the exponent derived the way the kernel derives it.
    /// </summary>
    internal static ulong Checksum32<TOperation>(MathBlockBitsKind kind, long from, long count)
        where TOperation : MathBlockBitsCandidates.IOp32
    {
        long total = 0;
        _ = Parallel.For(0, (int)((count + Chunk - 1) / Chunk), chunk =>
        {
            ulong sum = 0;
            var end = Math.Min(from + count, from + (((long)chunk + 1) * Chunk));
            for (var index = from + ((long)chunk * Chunk); index < end; index++)
            {
                var a = (uint)index;
                var b = kind switch
                {
                    MathBlockBitsKind.Binary => MathBlockBitsSweep.Second32(a),
                    MathBlockBitsKind.Scale => (uint)MathBlockBitsSweep.ScaleExponent32(a),
                    _ => 0u
                };
                sum += MathBlockBitsSweep.Mix32(a, TOperation.Apply(a, b));
            }

            _ = Interlocked.Add(ref total, unchecked((long)sum));
        });
        return unchecked((ulong)total);
    }

    /// <summary>The same for double precision.</summary>
    internal static ulong Checksum64<TOperation>(MathBlockBitsKind kind, long from, long count)
        where TOperation : MathBlockBitsCandidates.IOp64
    {
        long total = 0;
        _ = Parallel.For(0, (int)((count + Chunk - 1) / Chunk), chunk =>
        {
            ulong sum = 0;
            var end = Math.Min(from + count, from + (((long)chunk + 1) * Chunk));
            for (var index = from + ((long)chunk * Chunk); index < end; index++)
            {
                var a = MathBlockBitsSweep.Pattern64((ulong)index);
                var b = kind switch
                {
                    MathBlockBitsKind.Binary => MathBlockBitsSweep.Second64(a),
                    MathBlockBitsKind.Scale => (ulong)(uint)MathBlockBitsSweep.ScaleExponent64(a),
                    _ => 0ul
                };
                sum += MathBlockBitsSweep.Mix64(a, TOperation.Apply(a, b));
            }

            _ = Interlocked.Add(ref total, unchecked((long)sum));
        });
        return unchecked((ulong)total);
    }

    /// <summary>The checksum of the kernel that folds every function without a hardware candidate, over a range of operands.</summary>
    internal static ulong FoldChecksum(int bits, long from, long count)
    {
        long total = 0;
        _ = Parallel.For(0, (int)((count + Chunk - 1) / Chunk), chunk =>
        {
            ulong sum = 0;
            var end = Math.Min(from + count, from + (((long)chunk + 1) * Chunk));
            for (var index = from + ((long)chunk * Chunk); index < end; index++)
            {
                if (bits == 32)
                {
                    var a = (uint)index;
                    sum += MathBlockBitsSweep.Mix32(a, MathBlockBitsSweep.Fold32(a));
                }
                else
                {
                    var a = MathBlockBitsSweep.Pattern64((ulong)index);
                    sum += MathBlockBitsSweep.Mix64(a, MathBlockBitsSweep.Fold64(a));
                }
            }

            _ = Interlocked.Add(ref total, unchecked((long)sum));
        });
        return unchecked((ulong)total);
    }
}
