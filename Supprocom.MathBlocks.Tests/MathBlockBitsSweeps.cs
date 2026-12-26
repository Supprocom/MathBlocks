using System.Globalization;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;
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
    private const int ChunkShift = 20;
    private const long RandomFullCount = 100_000_000L;

    private static readonly ParallelOptions SweepParallelOptions = new() { MaxDegreeOfParallelism = Environment.ProcessorCount };
    private static readonly uint[] Edges32 = BuildEdges32();
    private static readonly ulong[] Edges64 = BuildEdges64();
    private static readonly int[] ScaleEdges = BuildScaleEdges();
    private static readonly int[] FullScaleExponents32 = [-1, 1, -23, -24, -126, -127, -149, 127];

    private static readonly Lazy<UnarySweepResult> CachedUnary32 = new(BuildFullUnary32);
    private static readonly Lazy<Dictionary<string, MathBlockBitsProof>> CachedBinary32 = new(BuildFullBinary32);
    private static readonly Lazy<Dictionary<string, MathBlockBitsProof>> CachedScale32 = new(BuildFullScale32);
    private static readonly Lazy<UnarySweepResult> CachedUnary64 = new(BuildFullUnary64);
    private static readonly Lazy<Dictionary<string, MathBlockBitsProof>> CachedBinary64 = new(BuildFullBinary64);
    private static readonly Lazy<Dictionary<string, MathBlockBitsProof>> CachedScale64 = new(BuildFullScale64);

    /// <summary>Gets the single-precision edge patterns: zeros, subnormals, the neighbours of every power of two, halves, integers around 2^23 and 2^24, infinities and NaNs of both signs.</summary>
    internal static IReadOnlyList<uint> SingleEdges => Edges32;

    /// <summary>Gets the double-precision edge patterns.</summary>
    internal static IReadOnlyList<ulong> DoubleEdges => Edges64;

    /// <summary>Gets the pre-grouped single-pass full proof for a case name when available.</summary>
    internal static bool TryGetFullGroupProof(string name, out MathBlockBitsProof proof)
    {
        var map = name switch
        {
            "abs/32/legacy" or "abs/32/hardware" or
            "neg/32/hardware" or
            "sign/32/legacy" or
            "trunc/32/legacy" or "trunc/32/hardware" or "trunc/32/hybrid" or "trunc/32/intrinsic" or
            "floor/32/legacy" or "floor/32/hardware" or "floor/32/hybrid" or "floor/32/intrinsic" or
            "ceil/32/legacy" or "ceil/32/hardware" or "ceil/32/hybrid" or "ceil/32/intrinsic" or
            "round/32/legacy" or "round/32/hardware" or "round/32/hybrid" or "round/32/intrinsic" or
            "ilogb/32/legacy" or "ilogb/32/hardware" or
            "isfinite/32/legacy" or "isfinite/32/hardware" or
            "isnan/32/legacy" or "isnan/32/hardware" or "isnan/32/selfcompare" or
            "nextup/32/hardware" or
            "nextdown/32/hardware" or
            "isinfinity/32/hardware" or
            "issubnormal/32/hardware" or
            "iszero/32/hardware" or
            "isnegative/32/hardware" => CachedUnary32.Value.Proofs,

            "copysign/32/legacy" or "copysign/32/hardware" or
            "min/32/legacy" or "min/32/hardware" or "min/32/hybrid" or
            "max/32/legacy" or "max/32/hardware" or "max/32/hybrid" or
            "equal/32/hardware" or
            "less/32/hardware" or
            "lessorequal/32/hardware" => CachedBinary32.Value,

            "scaleb/32/legacy" or "scaleb/32/hardware" or "scaleb/32/hybrid" => CachedScale32.Value,

            "abs/64/hardware" or
            "neg/64/hardware" or
            "sign/64/arithmetic" or
            "trunc/64/hardware" or "trunc/64/hybrid" or "trunc/64/intrinsic" or
            "floor/64/hardware" or "floor/64/hybrid" or "floor/64/intrinsic" or
            "ceil/64/hardware" or "ceil/64/hybrid" or "ceil/64/intrinsic" or
            "round/64/hardware" or "round/64/hybrid" or "round/64/intrinsic" or
            "ilogb/64/hardware" or
            "isfinite/64/hardware" or
            "isnan/64/hardware" or "isnan/64/selfcompare" or
            "nextup/64/hardware" or
            "nextdown/64/hardware" or
            "isinfinity/64/hardware" or
            "issubnormal/64/hardware" or
            "iszero/64/hardware" or
            "isnegative/64/hardware" => CachedUnary64.Value.Proofs,

            "copysign/64/hardware" or
            "min/64/hardware" or "min/64/hybrid" or
            "max/64/hardware" or "max/64/hybrid" or
            "equal/64/hardware" or
            "less/64/hardware" or
            "lessorequal/64/hardware" => CachedBinary64.Value,

            "scaleb/64/hardware" or "scaleb/64/hybrid" => CachedScale64.Value,

            _ => null
        };
        if (map is null)
        {
            proof = default;
            return false;
        }

        return map.TryGetValue(name, out proof);
    }

    /// <summary>Gets the full single-precision frexp, split and neighbour verification outcome computed during the fused unary pass.</summary>
    internal static (long Bad, string First) GetFullFrexpSingleOutcome()
    {
        var result = CachedUnary32.Value;
        return (result.FrexpBad, result.FrexpFirst);
    }

    /// <summary>Gets the full double-precision frexp, split and neighbour verification outcome computed during the fused unary pass.</summary>
    internal static (long Bad, string First) GetFullFrexpDoubleOutcome()
    {
        var result = CachedUnary64.Value;
        return (result.FrexpBad, result.FrexpFirst);
    }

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
                    _ = Parallel.For(0, chunks, SweepParallelOptions, chunk =>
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
                    _ = Parallel.For(0, chunks, SweepParallelOptions, chunk =>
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
                    _ = Parallel.For(0, chunks, SweepParallelOptions, chunk =>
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
                        _ = Parallel.For(0, fullChunks, SweepParallelOptions, chunk =>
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

                    _ = Parallel.For(0, chunks, SweepParallelOptions, chunk =>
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

                    _ = Parallel.For(0, chunks, SweepParallelOptions, chunk =>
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

                    _ = Parallel.For(0, chunks, SweepParallelOptions, chunk =>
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

    private sealed class UnarySweepResult(Dictionary<string, MathBlockBitsProof> proofs, long frexpBad, string frexpFirst)
    {
        public Dictionary<string, MathBlockBitsProof> Proofs { get; } = proofs;
        public long FrexpBad { get; } = frexpBad;
        public string FrexpFirst { get; } = frexpFirst;
    }

    private sealed class FusedSweepState(int count)
    {
        public readonly long[] Mismatches = new long[count];
        public readonly long[] NanOnly = new long[count];
        public readonly string?[] First = new string?[count];
        public long FrexpBad;
        public string? FrexpFirst;

        public void MergeInto(FusedSweepState target)
        {
            for (var i = 0; i < Mismatches.Length; i++)
            {
                target.Mismatches[i] += Mismatches[i];
                target.NanOnly[i] += NanOnly[i];
                target.First[i] ??= First[i];
            }

            target.FrexpBad += FrexpBad;
            target.FrexpFirst ??= FrexpFirst;
        }
    }

    private const int
        U32AbsLeg = 0, U32AbsHw = 1,
        U32NegHw = 2,
        U32SignLeg = 3,
        U32TruncLeg = 4, U32TruncHw = 5, U32TruncHyb = 6, U32TruncIntr = 7,
        U32FloorLeg = 8, U32FloorHw = 9, U32FloorHyb = 10, U32FloorIntr = 11,
        U32CeilLeg = 12, U32CeilHw = 13, U32CeilHyb = 14, U32CeilIntr = 15,
        U32RoundLeg = 16, U32RoundHw = 17, U32RoundHyb = 18, U32RoundIntr = 19,
        U32IlogbLeg = 20, U32IlogbHw = 21,
        U32IsFinLeg = 22, U32IsFinHw = 23,
        U32IsNaNLeg = 24, U32IsNaNHw = 25, U32IsNaNSelf = 26,
        U32NextUpHw = 27,
        U32NextDownHw = 28,
        U32IsInfHw = 29,
        U32IsSubHw = 30,
        U32IsZeroHw = 31,
        U32IsNegHw = 32,
        U32Count = 33;

    private const int
        B32CopyLeg = 0, B32CopyHw = 1,
        B32MinLeg = 2, B32MinHw = 3, B32MinHyb = 4,
        B32MaxLeg = 5, B32MaxHw = 6, B32MaxHyb = 7,
        B32EqHw = 8,
        B32LtHw = 9,
        B32LeHw = 10,
        B32Count = 11;

    private const int
        S32Leg = 0, S32Hw = 1, S32Hyb = 2,
        S32Count = 3;

    private const int
        U64AbsHw = 0,
        U64NegHw = 1,
        U64SignArith = 2,
        U64TruncHw = 3, U64TruncHyb = 4, U64TruncIntr = 5,
        U64FloorHw = 6, U64FloorHyb = 7, U64FloorIntr = 8,
        U64CeilHw = 9, U64CeilHyb = 10, U64CeilIntr = 11,
        U64RoundHw = 12, U64RoundHyb = 13, U64RoundIntr = 14,
        U64IlogbHw = 15,
        U64IsFinHw = 16,
        U64IsNaNHw = 17, U64IsNaNSelf = 18,
        U64NextUpHw = 19,
        U64NextDownHw = 20,
        U64IsInfHw = 21,
        U64IsSubHw = 22,
        U64IsZeroHw = 23,
        U64IsNegHw = 24,
        U64Count = 25;

    private const int
        B64CopyHw = 0,
        B64MinHw = 1, B64MinHyb = 2,
        B64MaxHw = 3, B64MaxHyb = 4,
        B64EqHw = 5,
        B64LtHw = 6,
        B64LeHw = 7,
        B64Count = 8;

    private const int
        S64Hw = 0, S64Hyb = 1,
        S64Count = 2;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void CheckSlot32(FusedSweepState state, int slot, uint a, uint b, uint reference, uint candidate, bool floatResult)
    {
        if (reference == candidate)
            return;
        state.Mismatches[slot]++;
        if (floatResult && IsNaN32(reference) && IsNaN32(candidate))
            state.NanOnly[slot]++;
        state.First[slot] ??= Describe32("mismatch", a, b, reference, candidate);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void CheckSlot64(FusedSweepState state, int slot, ulong a, ulong b, ulong reference, ulong candidate, bool floatResult)
    {
        if (reference == candidate)
            return;
        state.Mismatches[slot]++;
        if (floatResult && IsNaN64(reference) && IsNaN64(candidate))
            state.NanOnly[slot]++;
        state.First[slot] ??= Describe64("mismatch", a, b, reference, candidate);
    }

#pragma warning disable CS1718, MA0051 // Intentional x != x self-compare for isnan proof; fused single-pass sweep avoids 17 separate 2^32 loops
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalUnary32One(uint a, FusedSweepState state)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var hwIsNaN = float.IsNaN(x);
        var hwIsFinite = float.IsFinite(x);
        var hwIsNeg = float.IsNegative(x);
        var hwIsZero = x == 0f;

        var absRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Abs(x));
        var absLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Abs(x));
        var absHw = BitConverter.SingleToUInt32Bits(MathF.Abs(x));
        var diff = (absRef ^ absLeg) | (absRef ^ absHw);

        var negRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Negate(x));
        var negHw = BitConverter.SingleToUInt32Bits(-x);
        diff |= negRef ^ negHw;

        var signRef = (uint)MathBlockBits32.Sign(x);
        var signLeg = (uint)MathBlockLegacySinglePrimitives.Sign(x);
        diff |= signRef ^ signLeg;

        var truncRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Truncate(x));
        var truncLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Truncate(x));
        var truncHw = BitConverter.SingleToUInt32Bits(MathF.Truncate(x));
        var truncHyb = hwIsNaN ? a : truncHw;
        diff |= (truncRef ^ truncLeg) | (truncRef ^ truncHw) | (truncRef ^ truncHyb);

        var floorRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Floor(x));
        var floorLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Floor(x));
        var floorHw = BitConverter.SingleToUInt32Bits(MathF.Floor(x));
        var floorHyb = hwIsNaN ? a : floorHw;
        diff |= (floorRef ^ floorLeg) | (floorRef ^ floorHw) | (floorRef ^ floorHyb);

        var ceilRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Ceiling(x));
        var ceilLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Ceiling(x));
        var ceilHw = BitConverter.SingleToUInt32Bits(MathF.Ceiling(x));
        var ceilHyb = hwIsNaN ? a : ceilHw;
        diff |= (ceilRef ^ ceilLeg) | (ceilRef ^ ceilHw) | (ceilRef ^ ceilHyb);

        var roundRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Round(x));
        var roundLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Round(x));
        var roundHw = BitConverter.SingleToUInt32Bits(MathF.Round(x, MidpointRounding.ToEven));
        var roundHyb = hwIsNaN ? a : roundHw;
        diff |= (roundRef ^ roundLeg) | (roundRef ^ roundHw) | (roundRef ^ roundHyb);

        if (Sse41.IsSupported)
        {
            var xv = Vector128.CreateScalarUnsafe(x);
            diff |= truncRef ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToZeroScalar(xv).ToScalar());
            diff |= floorRef ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToNegativeInfinityScalar(xv).ToScalar());
            diff |= ceilRef ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToPositiveInfinityScalar(xv).ToScalar());
            diff |= roundRef ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToNearestIntegerScalar(xv).ToScalar());
        }

        var ilogbRef = (uint)MathBlockBits32.ILogB(x);
        var ilogbLeg = (uint)MathBlockLegacySinglePrimitives.ILogB(x);
        var hwILogB = MathF.ILogB(x);
        diff |= (ilogbRef ^ ilogbLeg) | (ilogbRef ^ (uint)hwILogB);

        var nextUpRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x));
        var hwBitInc = BitConverter.SingleToUInt32Bits(MathF.BitIncrement(x));
        diff |= nextUpRef ^ hwBitInc;

        var nextDownRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x));
        var hwBitDec = BitConverter.SingleToUInt32Bits(MathF.BitDecrement(x));
        diff |= nextDownRef ^ hwBitDec;

        var finRef = MathBlockBits32.IsFinite(x);
        var finLeg = MathBlockLegacySinglePrimitives.IsFinite(x);
        var nanRef = MathBlockBits32.IsNaN(x);
        var nanLeg = MathBlockLegacySinglePrimitives.IsNaN(x);
        var nanSelf = x != x;
        var infRef = MathBlockBits32.IsInfinity(x);
        var infHw = float.IsInfinity(x);
        var subRef = MathBlockBits32.IsSubnormal(x);
        var subHw = float.IsSubnormal(x);
        var zeroRef = MathBlockBits32.IsZero(x);
        var negBoolRef = MathBlockBits32.IsNegative(x);
        var bDiff = (finRef ^ finLeg) | (finRef ^ hwIsFinite)
            | (nanRef ^ nanLeg) | (nanRef ^ hwIsNaN) | (nanRef ^ nanSelf)
            | (infRef ^ infHw) | (subRef ^ subHw)
            | (zeroRef ^ hwIsZero) | (negBoolRef ^ hwIsNeg);

        var mantissa = MathBlockBits32.Frexp(x, out var exponent);
        bool frexpOk;
        if (!hwIsFinite || hwIsZero)
        {
            frexpOk = BitConverter.SingleToUInt32Bits(mantissa) == a && exponent == 0;
        }
        else
        {
            var magnitude = MathF.Abs(mantissa);
            frexpOk = magnitude >= 0.5f && magnitude < 1f && float.IsNegative(mantissa) == hwIsNeg
                && BitConverter.SingleToUInt32Bits(MathF.ScaleB(mantissa, exponent)) == a
                && exponent == hwILogB + 1;
        }

        var expField = MathBlockBits32.ExponentField(x);
        var manField = MathBlockBits32.MantissaField(x);
        frexpOk &= expField == (int)((a >> 23) & 0xffu) && manField == (a & 0x007f_ffffu)
            && BitConverter.SingleToUInt32Bits(MathBlockBits32.Compose(hwIsNeg, expField, manField)) == a
            && (hwIsNaN ? nextUpRef == a : nextUpRef == hwBitInc && nextDownRef == hwBitDec);

        if ((diff | (bDiff ? 1u : 0u) | (frexpOk ? 0u : 1u)) != 0u)
            RecordUnary32Mismatch(a, (diff | (bDiff ? 1u : 0u)) != 0u, !frexpOk, state);
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void RecordUnary32Mismatch(uint a, bool checkOps, bool checkFrexp, FusedSweepState state)
    {
        if (checkOps)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var hwIsNaN = float.IsNaN(x);

            var absRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Abs(x));
            CheckSlot32(state, U32AbsLeg, a, 0u, absRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Abs(x)), true);
            CheckSlot32(state, U32AbsHw, a, 0u, absRef, BitConverter.SingleToUInt32Bits(MathF.Abs(x)), true);

            CheckSlot32(state, U32NegHw, a, 0u, BitConverter.SingleToUInt32Bits(MathBlockBits32.Negate(x)), BitConverter.SingleToUInt32Bits(-x), true);
            CheckSlot32(state, U32SignLeg, a, 0u, (uint)MathBlockBits32.Sign(x), (uint)MathBlockLegacySinglePrimitives.Sign(x), false);

            var truncRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Truncate(x));
            var truncHw = BitConverter.SingleToUInt32Bits(MathF.Truncate(x));
            CheckSlot32(state, U32TruncLeg, a, 0u, truncRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Truncate(x)), true);
            CheckSlot32(state, U32TruncHw, a, 0u, truncRef, truncHw, true);
            CheckSlot32(state, U32TruncHyb, a, 0u, truncRef, hwIsNaN ? a : truncHw, true);

            var floorRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Floor(x));
            var floorHw = BitConverter.SingleToUInt32Bits(MathF.Floor(x));
            CheckSlot32(state, U32FloorLeg, a, 0u, floorRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Floor(x)), true);
            CheckSlot32(state, U32FloorHw, a, 0u, floorRef, floorHw, true);
            CheckSlot32(state, U32FloorHyb, a, 0u, floorRef, hwIsNaN ? a : floorHw, true);

            var ceilRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Ceiling(x));
            var ceilHw = BitConverter.SingleToUInt32Bits(MathF.Ceiling(x));
            CheckSlot32(state, U32CeilLeg, a, 0u, ceilRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Ceiling(x)), true);
            CheckSlot32(state, U32CeilHw, a, 0u, ceilRef, ceilHw, true);
            CheckSlot32(state, U32CeilHyb, a, 0u, ceilRef, hwIsNaN ? a : ceilHw, true);

            var roundRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Round(x));
            var roundHw = BitConverter.SingleToUInt32Bits(MathF.Round(x, MidpointRounding.ToEven));
            CheckSlot32(state, U32RoundLeg, a, 0u, roundRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Round(x)), true);
            CheckSlot32(state, U32RoundHw, a, 0u, roundRef, roundHw, true);
            CheckSlot32(state, U32RoundHyb, a, 0u, roundRef, hwIsNaN ? a : roundHw, true);

            if (Sse41.IsSupported)
            {
                var xv = Vector128.CreateScalarUnsafe(x);
                CheckSlot32(state, U32TruncIntr, a, 0u, truncRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToZeroScalar(xv).ToScalar()), true);
                CheckSlot32(state, U32FloorIntr, a, 0u, floorRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToNegativeInfinityScalar(xv).ToScalar()), true);
                CheckSlot32(state, U32CeilIntr, a, 0u, ceilRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToPositiveInfinityScalar(xv).ToScalar()), true);
                CheckSlot32(state, U32RoundIntr, a, 0u, roundRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToNearestIntegerScalar(xv).ToScalar()), true);
            }

            var ilogbRef = (uint)MathBlockBits32.ILogB(x);
            CheckSlot32(state, U32IlogbLeg, a, 0u, ilogbRef, (uint)MathBlockLegacySinglePrimitives.ILogB(x), false);
            CheckSlot32(state, U32IlogbHw, a, 0u, ilogbRef, (uint)MathF.ILogB(x), false);

            var finRef = MathBlockBits32.IsFinite(x) ? 1u : 0u;
            CheckSlot32(state, U32IsFinLeg, a, 0u, finRef, MathBlockLegacySinglePrimitives.IsFinite(x) ? 1u : 0u, false);
            CheckSlot32(state, U32IsFinHw, a, 0u, finRef, float.IsFinite(x) ? 1u : 0u, false);

            var nanRef = MathBlockBits32.IsNaN(x) ? 1u : 0u;
            CheckSlot32(state, U32IsNaNLeg, a, 0u, nanRef, MathBlockLegacySinglePrimitives.IsNaN(x) ? 1u : 0u, false);
            CheckSlot32(state, U32IsNaNHw, a, 0u, nanRef, hwIsNaN ? 1u : 0u, false);
            CheckSlot32(state, U32IsNaNSelf, a, 0u, nanRef, (x != x) ? 1u : 0u, false);

            CheckSlot32(state, U32NextUpHw, a, 0u, BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)), BitConverter.SingleToUInt32Bits(MathF.BitIncrement(x)), true);
            CheckSlot32(state, U32NextDownHw, a, 0u, BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x)), BitConverter.SingleToUInt32Bits(MathF.BitDecrement(x)), true);
            CheckSlot32(state, U32IsInfHw, a, 0u, MathBlockBits32.IsInfinity(x) ? 1u : 0u, float.IsInfinity(x) ? 1u : 0u, false);
            CheckSlot32(state, U32IsSubHw, a, 0u, MathBlockBits32.IsSubnormal(x) ? 1u : 0u, float.IsSubnormal(x) ? 1u : 0u, false);
            CheckSlot32(state, U32IsZeroHw, a, 0u, MathBlockBits32.IsZero(x) ? 1u : 0u, (x == 0f) ? 1u : 0u, false);
            CheckSlot32(state, U32IsNegHw, a, 0u, MathBlockBits32.IsNegative(x) ? 1u : 0u, float.IsNegative(x) ? 1u : 0u, false);
        }

        if (checkFrexp)
        {
            state.FrexpBad++;
            state.FrexpFirst ??= a.ToString("x8", CultureInfo.InvariantCulture);
        }
    }
#pragma warning restore CS1718, MA0051

#pragma warning disable CS1718 // Intentional x != x self-compare for isnan proof
    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32Pure(uint start, bool expectedNeg, int expField)
    {
        var diff = 0u;
        var bDiff = false;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var hwIsNaN = float.IsNaN(x);
            var hwIsFinite = float.IsFinite(x);
            var hwIsNeg = float.IsNegative(x);
            var hwIsZero = x == 0f;

            var absRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Abs(x));
            diff |= (absRef ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Abs(x)))
                | (absRef ^ BitConverter.SingleToUInt32Bits(MathF.Abs(x)));
            diff |= BitConverter.SingleToUInt32Bits(MathBlockBits32.Negate(x)) ^ BitConverter.SingleToUInt32Bits(-x);
            diff |= (uint)MathBlockBits32.Sign(x) ^ (uint)MathBlockLegacySinglePrimitives.Sign(x);

            var finRef = MathBlockBits32.IsFinite(x);
            var nanRef = MathBlockBits32.IsNaN(x);
            bDiff |= (finRef ^ MathBlockLegacySinglePrimitives.IsFinite(x)) | (finRef ^ hwIsFinite) | !hwIsFinite
                | (nanRef ^ MathBlockLegacySinglePrimitives.IsNaN(x)) | (nanRef ^ hwIsNaN) | (nanRef ^ (x != x)) | hwIsNaN
                | (MathBlockBits32.IsInfinity(x) ^ float.IsInfinity(x))
                | (MathBlockBits32.IsSubnormal(x) ^ float.IsSubnormal(x))
                | (MathBlockBits32.IsZero(x) ^ hwIsZero) | hwIsZero
                | (MathBlockBits32.IsNegative(x) ^ hwIsNeg) | (hwIsNeg ^ expectedNeg);

            var ef = MathBlockBits32.ExponentField(x);
            var mf = MathBlockBits32.MantissaField(x);
            diff |= (uint)(ef ^ expField)
                | (mf ^ (a & 0x007f_ffffu))
                | (BitConverter.SingleToUInt32Bits(MathBlockBits32.Compose(hwIsNeg, ef, mf)) ^ a);
        }

        return (diff | (bDiff ? 1u : 0u)) != 0u;
    }
#pragma warning restore CS1718

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32Trunc(uint start)
    {
        var diff = 0u;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var refBits = BitConverter.SingleToUInt32Bits(MathBlockBits32.Truncate(x));
            diff |= (refBits ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Truncate(x)))
                | (refBits ^ BitConverter.SingleToUInt32Bits(MathF.Truncate(x)));
            if (Sse41.IsSupported)
                diff |= refBits ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToZeroScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32Floor(uint start)
    {
        var diff = 0u;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var refBits = BitConverter.SingleToUInt32Bits(MathBlockBits32.Floor(x));
            diff |= (refBits ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Floor(x)))
                | (refBits ^ BitConverter.SingleToUInt32Bits(MathF.Floor(x)));
            if (Sse41.IsSupported)
                diff |= refBits ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToNegativeInfinityScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32Ceil(uint start)
    {
        var diff = 0u;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var refBits = BitConverter.SingleToUInt32Bits(MathBlockBits32.Ceiling(x));
            diff |= (refBits ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Ceiling(x)))
                | (refBits ^ BitConverter.SingleToUInt32Bits(MathF.Ceiling(x)));
            if (Sse41.IsSupported)
                diff |= refBits ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToPositiveInfinityScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32Round(uint start)
    {
        var diff = 0u;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var refBits = BitConverter.SingleToUInt32Bits(MathBlockBits32.Round(x));
            diff |= (refBits ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Round(x)))
                | (refBits ^ BitConverter.SingleToUInt32Bits(MathF.Round(x, MidpointRounding.ToEven)));
            if (Sse41.IsSupported)
                diff |= refBits ^ BitConverter.SingleToUInt32Bits(Sse41.RoundToNearestIntegerScalar(Vector128.CreateScalarUnsafe(x)).ToScalar());
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32ILogB(uint start, int expectedILogB)
    {
        var diff = 0u;
        var expectedBits = unchecked((uint)expectedILogB);
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var refVal = (uint)MathBlockBits32.ILogB(x);
            var legVal = (uint)MathBlockLegacySinglePrimitives.ILogB(x);
            var hwVal = (uint)MathF.ILogB(x);
            diff |= (refVal ^ legVal) | (refVal ^ hwVal) | (hwVal ^ expectedBits);
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32Next(uint start)
    {
        var diff = 0u;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            diff |= BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)) ^ BitConverter.SingleToUInt32Bits(MathF.BitIncrement(x));
            diff |= BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x)) ^ BitConverter.SingleToUInt32Bits(MathF.BitDecrement(x));
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepUnary32Frexp(uint start, bool expectedNeg, int expectedExp)
    {
        var diff = 0u;
        var expectedExpBits = unchecked((uint)expectedExp);
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var mantissa = MathBlockBits32.Frexp(x, out var exponent);
            var magBits = BitConverter.SingleToUInt32Bits(MathF.Abs(mantissa));
            diff |= (magBits & 0xff80_0000u) ^ 0x3f00_0000u;
            diff |= (float.IsNegative(mantissa) ^ expectedNeg) ? 1u : 0u;
            diff |= BitConverter.SingleToUInt32Bits(MathF.ScaleB(mantissa, exponent)) ^ a;
            diff |= (uint)exponent ^ expectedExpBits;
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalUnary32SpecialRound(uint a, float x, bool hwIsNaN, FusedSweepState state)
    {
        var truncRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Truncate(x));
        var truncHw = BitConverter.SingleToUInt32Bits(MathF.Truncate(x));
        CheckSlot32(state, U32TruncLeg, a, 0u, truncRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Truncate(x)), true);
        CheckSlot32(state, U32TruncHw, a, 0u, truncRef, truncHw, true);
        CheckSlot32(state, U32TruncHyb, a, 0u, truncRef, hwIsNaN ? a : truncHw, true);

        var floorRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Floor(x));
        var floorHw = BitConverter.SingleToUInt32Bits(MathF.Floor(x));
        CheckSlot32(state, U32FloorLeg, a, 0u, floorRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Floor(x)), true);
        CheckSlot32(state, U32FloorHw, a, 0u, floorRef, floorHw, true);
        CheckSlot32(state, U32FloorHyb, a, 0u, floorRef, hwIsNaN ? a : floorHw, true);

        var ceilRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Ceiling(x));
        var ceilHw = BitConverter.SingleToUInt32Bits(MathF.Ceiling(x));
        CheckSlot32(state, U32CeilLeg, a, 0u, ceilRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Ceiling(x)), true);
        CheckSlot32(state, U32CeilHw, a, 0u, ceilRef, ceilHw, true);
        CheckSlot32(state, U32CeilHyb, a, 0u, ceilRef, hwIsNaN ? a : ceilHw, true);

        var roundRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Round(x));
        var roundHw = BitConverter.SingleToUInt32Bits(MathF.Round(x, MidpointRounding.ToEven));
        CheckSlot32(state, U32RoundLeg, a, 0u, roundRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Round(x)), true);
        CheckSlot32(state, U32RoundHw, a, 0u, roundRef, roundHw, true);
        CheckSlot32(state, U32RoundHyb, a, 0u, roundRef, hwIsNaN ? a : roundHw, true);

        if (Sse41.IsSupported)
        {
            var xv = Vector128.CreateScalarUnsafe(x);
            CheckSlot32(state, U32TruncIntr, a, 0u, truncRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToZeroScalar(xv).ToScalar()), true);
            CheckSlot32(state, U32FloorIntr, a, 0u, floorRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToNegativeInfinityScalar(xv).ToScalar()), true);
            CheckSlot32(state, U32CeilIntr, a, 0u, ceilRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToPositiveInfinityScalar(xv).ToScalar()), true);
            CheckSlot32(state, U32RoundIntr, a, 0u, roundRef, BitConverter.SingleToUInt32Bits(Sse41.RoundToNearestIntegerScalar(xv).ToScalar()), true);
        }
    }

#pragma warning disable CS1718 // Intentional x != x self-compare for isnan proof
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalUnary32SpecialOther(uint a, float x, bool hwIsNaN, FusedSweepState state)
    {
        var absRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Abs(x));
        CheckSlot32(state, U32AbsLeg, a, 0u, absRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Abs(x)), true);
        CheckSlot32(state, U32AbsHw, a, 0u, absRef, BitConverter.SingleToUInt32Bits(MathF.Abs(x)), true);
        CheckSlot32(state, U32NegHw, a, 0u, BitConverter.SingleToUInt32Bits(MathBlockBits32.Negate(x)), BitConverter.SingleToUInt32Bits(-x), true);
        CheckSlot32(state, U32SignLeg, a, 0u, (uint)MathBlockBits32.Sign(x), (uint)MathBlockLegacySinglePrimitives.Sign(x), false);

        var ilogbRef = (uint)MathBlockBits32.ILogB(x);
        var hwILogB = MathF.ILogB(x);
        CheckSlot32(state, U32IlogbLeg, a, 0u, ilogbRef, (uint)MathBlockLegacySinglePrimitives.ILogB(x), false);
        CheckSlot32(state, U32IlogbHw, a, 0u, ilogbRef, (uint)hwILogB, false);

        var hwIsFinite = float.IsFinite(x);
        var finRef = MathBlockBits32.IsFinite(x) ? 1u : 0u;
        CheckSlot32(state, U32IsFinLeg, a, 0u, finRef, MathBlockLegacySinglePrimitives.IsFinite(x) ? 1u : 0u, false);
        CheckSlot32(state, U32IsFinHw, a, 0u, finRef, hwIsFinite ? 1u : 0u, false);

        var nanRef = MathBlockBits32.IsNaN(x) ? 1u : 0u;
        CheckSlot32(state, U32IsNaNLeg, a, 0u, nanRef, MathBlockLegacySinglePrimitives.IsNaN(x) ? 1u : 0u, false);
        CheckSlot32(state, U32IsNaNHw, a, 0u, nanRef, hwIsNaN ? 1u : 0u, false);
        CheckSlot32(state, U32IsNaNSelf, a, 0u, nanRef, (x != x) ? 1u : 0u, false);

        var nextUpRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x));
        var hwBitInc = BitConverter.SingleToUInt32Bits(MathF.BitIncrement(x));
        CheckSlot32(state, U32NextUpHw, a, 0u, nextUpRef, hwBitInc, true);

        var nextDownRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x));
        var hwBitDec = BitConverter.SingleToUInt32Bits(MathF.BitDecrement(x));
        CheckSlot32(state, U32NextDownHw, a, 0u, nextDownRef, hwBitDec, true);

        CheckSlot32(state, U32IsInfHw, a, 0u, MathBlockBits32.IsInfinity(x) ? 1u : 0u, float.IsInfinity(x) ? 1u : 0u, false);
        CheckSlot32(state, U32IsSubHw, a, 0u, MathBlockBits32.IsSubnormal(x) ? 1u : 0u, float.IsSubnormal(x) ? 1u : 0u, false);
        var hwIsZero = x == 0f;
        CheckSlot32(state, U32IsZeroHw, a, 0u, MathBlockBits32.IsZero(x) ? 1u : 0u, hwIsZero ? 1u : 0u, false);
        var hwIsNeg = float.IsNegative(x);
        CheckSlot32(state, U32IsNegHw, a, 0u, MathBlockBits32.IsNegative(x) ? 1u : 0u, hwIsNeg ? 1u : 0u, false);

        var mantissa = MathBlockBits32.Frexp(x, out var exponent);
        bool frexpOk;
        if (!hwIsFinite || hwIsZero)
        {
            frexpOk = BitConverter.SingleToUInt32Bits(mantissa) == a && exponent == 0;
        }
        else
        {
            var magBits = BitConverter.SingleToUInt32Bits(MathF.Abs(mantissa));
            frexpOk = ((magBits & 0xff80_0000u) ^ 0x3f00_0000u) == 0u && float.IsNegative(mantissa) == hwIsNeg
                && BitConverter.SingleToUInt32Bits(MathF.ScaleB(mantissa, exponent)) == a
                && exponent == hwILogB + 1;
        }

        var expField = MathBlockBits32.ExponentField(x);
        var manField = MathBlockBits32.MantissaField(x);
        frexpOk &= expField == (int)((a >> 23) & 0xffu) && manField == (a & 0x007f_ffffu)
            && BitConverter.SingleToUInt32Bits(MathBlockBits32.Compose(hwIsNeg, expField, manField)) == a
            && (hwIsNaN ? nextUpRef == a : nextUpRef == hwBitInc && nextDownRef == hwBitDec);
        if (!frexpOk)
        {
            state.FrexpBad++;
            state.FrexpFirst ??= a.ToString("x8", CultureInfo.InvariantCulture);
        }
    }
#pragma warning restore CS1718

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepUnary32SpecialChunk(uint start, FusedSweepState state)
    {
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var hwIsNaN = float.IsNaN(x);
            EvalUnary32SpecialRound(a, x, hwIsNaN, state);
            EvalUnary32SpecialOther(a, x, hwIsNaN, state);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepUnary32Chunk(int chunk, FusedSweepState local)
    {
        var start = (uint)chunk << ChunkShift;
        var expField = (int)((start >> 23) & 0xffu);
        if (expField >= 1 && expField <= 254)
        {
            var expectedNeg = (start & 0x8000_0000u) != 0u;
            var expectedILogB = expField - 127;
            if (SweepUnary32Pure(start, expectedNeg, expField)
                || SweepUnary32Trunc(start)
                || SweepUnary32Floor(start)
                || SweepUnary32Ceil(start)
                || SweepUnary32Round(start)
                || SweepUnary32ILogB(start, expectedILogB)
                || SweepUnary32Next(start)
                || SweepUnary32Frexp(start, expectedNeg, expectedILogB + 1))
            {
                var a = start;
                for (uint i = Chunk; i != 0u; i--, a++)
                    EvalUnary32One(a, local);
            }

            return;
        }

        if (expField == 0)
        {
            var a = start;
            for (uint i = Chunk; i != 0u; i--, a++)
                EvalUnary32One(a, local);
            return;
        }

        SweepUnary32SpecialChunk(start, local);
    }

    private static UnarySweepResult BuildFullUnary32()
    {
        var edges = Edges32;
        var merged = new FusedSweepState(U32Count);
        for (var i = 0; i < edges.Length; i++)
            EvalUnary32One(edges[i], merged);

        var mergeLock = new Lock();
        const int chunks = 1 << (32 - ChunkShift);
        _ = Parallel.For(
            0,
            chunks,
            SweepParallelOptions,
            static () => new FusedSweepState(U32Count),
            static (chunk, _, local) =>
            {
                SweepUnary32Chunk(chunk, local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var inputs = (long)edges.Length + (1L << 32);
        MathBlockBitsProof Proof(int slot) => new(inputs, merged.Mismatches[slot], merged.NanOnly[slot], merged.First[slot] ?? string.Empty);

        var map = new Dictionary<string, MathBlockBitsProof>(U32Count, StringComparer.Ordinal)
        {
            ["abs/32/legacy"] = Proof(U32AbsLeg),
            ["abs/32/hardware"] = Proof(U32AbsHw),
            ["neg/32/hardware"] = Proof(U32NegHw),
            ["sign/32/legacy"] = Proof(U32SignLeg),
            ["trunc/32/legacy"] = Proof(U32TruncLeg),
            ["trunc/32/hardware"] = Proof(U32TruncHw),
            ["trunc/32/hybrid"] = Proof(U32TruncHyb),
            ["floor/32/legacy"] = Proof(U32FloorLeg),
            ["floor/32/hardware"] = Proof(U32FloorHw),
            ["floor/32/hybrid"] = Proof(U32FloorHyb),
            ["ceil/32/legacy"] = Proof(U32CeilLeg),
            ["ceil/32/hardware"] = Proof(U32CeilHw),
            ["ceil/32/hybrid"] = Proof(U32CeilHyb),
            ["round/32/legacy"] = Proof(U32RoundLeg),
            ["round/32/hardware"] = Proof(U32RoundHw),
            ["round/32/hybrid"] = Proof(U32RoundHyb),
            ["ilogb/32/legacy"] = Proof(U32IlogbLeg),
            ["ilogb/32/hardware"] = Proof(U32IlogbHw),
            ["isfinite/32/legacy"] = Proof(U32IsFinLeg),
            ["isfinite/32/hardware"] = Proof(U32IsFinHw),
            ["isnan/32/legacy"] = Proof(U32IsNaNLeg),
            ["isnan/32/hardware"] = Proof(U32IsNaNHw),
            ["isnan/32/selfcompare"] = Proof(U32IsNaNSelf),
            ["nextup/32/hardware"] = Proof(U32NextUpHw),
            ["nextdown/32/hardware"] = Proof(U32NextDownHw),
            ["isinfinity/32/hardware"] = Proof(U32IsInfHw),
            ["issubnormal/32/hardware"] = Proof(U32IsSubHw),
            ["iszero/32/hardware"] = Proof(U32IsZeroHw),
            ["isnegative/32/hardware"] = Proof(U32IsNegHw)
        };
        if (Sse41.IsSupported)
        {
            map["trunc/32/intrinsic"] = Proof(U32TruncIntr);
            map["floor/32/intrinsic"] = Proof(U32FloorIntr);
            map["ceil/32/intrinsic"] = Proof(U32CeilIntr);
            map["round/32/intrinsic"] = Proof(U32RoundIntr);
        }

        return new UnarySweepResult(map, merged.FrexpBad, merged.FrexpFirst ?? string.Empty);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalBinary32One(uint a, uint b, FusedSweepState state)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var y = BitConverter.UInt32BitsToSingle(b);
        var anyNaN = float.IsNaN(x) || float.IsNaN(y);

        var copyRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.CopySign(x, y));
        var copyLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.CopySign(x, y));
        var copyHw = BitConverter.SingleToUInt32Bits(MathF.CopySign(x, y));
        var diff = (copyRef ^ copyLeg) | (copyRef ^ copyHw);

        var minRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Min(x, y));
        var minLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Min(x, y));
        var minHw = BitConverter.SingleToUInt32Bits(MathF.Min(x, y));
        var minHyb = anyNaN ? MathBlockBits32.CanonicalNaNBits : minHw;
        diff |= (minRef ^ minLeg) | (minRef ^ minHw) | (minRef ^ minHyb);

        var maxRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Max(x, y));
        var maxLeg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Max(x, y));
        var maxHw = BitConverter.SingleToUInt32Bits(MathF.Max(x, y));
        var maxHyb = anyNaN ? MathBlockBits32.CanonicalNaNBits : maxHw;
        diff |= (maxRef ^ maxLeg) | (maxRef ^ maxHw) | (maxRef ^ maxHyb);

        var bDiff = (MathBlockBits32.Equal(x, y) ^ (x == y))
            | (MathBlockBits32.Less(x, y) ^ (x < y))
            | (MathBlockBits32.LessOrEqual(x, y) ^ (x <= y));

        if ((diff | (bDiff ? 1u : 0u)) != 0u)
            RecordBinary32Mismatch(a, b, state);
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void RecordBinary32Mismatch(uint a, uint b, FusedSweepState state)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var y = BitConverter.UInt32BitsToSingle(b);
        var anyNaN = float.IsNaN(x) || float.IsNaN(y);

        var copyRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.CopySign(x, y));
        CheckSlot32(state, B32CopyLeg, a, b, copyRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.CopySign(x, y)), true);
        CheckSlot32(state, B32CopyHw, a, b, copyRef, BitConverter.SingleToUInt32Bits(MathF.CopySign(x, y)), true);

        var minRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Min(x, y));
        var minHw = BitConverter.SingleToUInt32Bits(MathF.Min(x, y));
        CheckSlot32(state, B32MinLeg, a, b, minRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Min(x, y)), true);
        CheckSlot32(state, B32MinHw, a, b, minRef, minHw, true);
        CheckSlot32(state, B32MinHyb, a, b, minRef, anyNaN ? MathBlockBits32.CanonicalNaNBits : minHw, true);

        var maxRef = BitConverter.SingleToUInt32Bits(MathBlockBits32.Max(x, y));
        var maxHw = BitConverter.SingleToUInt32Bits(MathF.Max(x, y));
        CheckSlot32(state, B32MaxLeg, a, b, maxRef, BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Max(x, y)), true);
        CheckSlot32(state, B32MaxHw, a, b, maxRef, maxHw, true);
        CheckSlot32(state, B32MaxHyb, a, b, maxRef, anyNaN ? MathBlockBits32.CanonicalNaNBits : maxHw, true);

        CheckSlot32(state, B32EqHw, a, b, MathBlockBits32.Equal(x, y) ? 1u : 0u, (x == y) ? 1u : 0u, false);
        CheckSlot32(state, B32LtHw, a, b, MathBlockBits32.Less(x, y) ? 1u : 0u, (x < y) ? 1u : 0u, false);
        CheckSlot32(state, B32LeHw, a, b, MathBlockBits32.LessOrEqual(x, y) ? 1u : 0u, (x <= y) ? 1u : 0u, false);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepBinary32RandomChunk(int chunk, FusedSweepState local)
    {
        var from = (long)chunk * Chunk;
        var to = Math.Min(RandomFullCount, from + Chunk);
        for (var index = from; index < to; index++)
        {
            var random = MathBlockBitsSweep.Split((ulong)index + 0x51ed_270bul);
            var a = (uint)(random >> 20) ^ (uint)(random << 3);
            var b = Partner32(a, MathBlockBitsSweep.Split(random));
            EvalBinary32One(a, b, local);
        }
    }

    private static Dictionary<string, MathBlockBitsProof> BuildFullBinary32()
    {
        var edges = Edges32;
        var merged = new FusedSweepState(B32Count);
        var mergeLock = new Lock();
        _ = Parallel.For(
            0,
            edges.Length,
            SweepParallelOptions,
            static () => new FusedSweepState(B32Count),
            (i, _, local) =>
            {
                var a = edges[i];
                for (var j = 0; j < edges.Length; j++)
                    EvalBinary32One(a, edges[j], local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var chunks = (int)((RandomFullCount + Chunk - 1) / Chunk);
        _ = Parallel.For(
            0,
            chunks,
            SweepParallelOptions,
            static () => new FusedSweepState(B32Count),
            static (chunk, _, local) =>
            {
                SweepBinary32RandomChunk(chunk, local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var inputs = ((long)edges.Length * edges.Length) + RandomFullCount;
        MathBlockBitsProof Proof(int slot) => new(inputs, merged.Mismatches[slot], merged.NanOnly[slot], merged.First[slot] ?? string.Empty);

        return new Dictionary<string, MathBlockBitsProof>(B32Count, StringComparer.Ordinal)
        {
            ["copysign/32/legacy"] = Proof(B32CopyLeg),
            ["copysign/32/hardware"] = Proof(B32CopyHw),
            ["min/32/legacy"] = Proof(B32MinLeg),
            ["min/32/hardware"] = Proof(B32MinHw),
            ["min/32/hybrid"] = Proof(B32MinHyb),
            ["max/32/legacy"] = Proof(B32MaxLeg),
            ["max/32/hardware"] = Proof(B32MaxHw),
            ["max/32/hybrid"] = Proof(B32MaxHyb),
            ["equal/32/hardware"] = Proof(B32EqHw),
            ["less/32/hardware"] = Proof(B32LtHw),
            ["lessorequal/32/hardware"] = Proof(B32LeHw)
        };
    }

    private interface IScaleExp
    {
        static abstract int Value { get; }
    }

    private readonly struct ExpM1 : IScaleExp
    {
        public static int Value => -1;
    }

    private readonly struct ExpP1 : IScaleExp
    {
        public static int Value => 1;
    }

    private readonly struct ExpM23 : IScaleExp
    {
        public static int Value => -23;
    }

    private readonly struct ExpM24 : IScaleExp
    {
        public static int Value => -24;
    }

    private readonly struct ExpM126 : IScaleExp
    {
        public static int Value => -126;
    }

    private readonly struct ExpM127 : IScaleExp
    {
        public static int Value => -127;
    }

    private readonly struct ExpM149 : IScaleExp
    {
        public static int Value => -149;
    }

    private readonly struct ExpP127 : IScaleExp
    {
        public static int Value => 127;
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void RecordScale32Slots(uint a, int exp, uint r, uint leg, uint hw, uint hyb, FusedSweepState state)
    {
        var b = unchecked((uint)exp);
        CheckSlot32(state, S32Leg, a, b, r, leg, true);
        CheckSlot32(state, S32Hw, a, b, r, hw, true);
        CheckSlot32(state, S32Hyb, a, b, r, hyb, true);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalScale32One(uint a, float x, bool hwIsNaN, int exp, FusedSweepState state)
    {
        var r = BitConverter.SingleToUInt32Bits(MathBlockBits32.ScaleB(x, exp));
        var leg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.ScaleB(x, exp));
        var hw = BitConverter.SingleToUInt32Bits(MathF.ScaleB(x, exp));
        var hyb = hwIsNaN ? a : hw;
        if (((r ^ leg) | (r ^ hw) | (r ^ hyb)) != 0u)
            RecordScale32Slots(a, exp, r, leg, hw, hyb, state);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static bool SweepScale32NonNaNExp<TExp>(uint start)
        where TExp : IScaleExp
    {
        var diff = 0u;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var r = BitConverter.SingleToUInt32Bits(MathBlockBits32.ScaleB(x, TExp.Value));
            var leg = BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.ScaleB(x, TExp.Value));
            var hw = BitConverter.SingleToUInt32Bits(MathF.ScaleB(x, TExp.Value));
            diff |= (r ^ leg) | (r ^ hw);
        }

        return diff != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepScale32SpecialExp<TExp>(uint start, FusedSweepState state)
        where TExp : IScaleExp
    {
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            EvalScale32One(a, x, float.IsNaN(x), TExp.Value, state);
        }
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void ReplayScale32Chunk(uint start, FusedSweepState state)
    {
        var exps = FullScaleExponents32;
        var a = start;
        for (uint i = Chunk; i != 0u; i--, a++)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var hwIsNaN = float.IsNaN(x);
            for (var e = 0; e < exps.Length; e++)
                EvalScale32One(a, x, hwIsNaN, exps[e], state);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepScale32RandomChunk(int chunk, FusedSweepState local)
    {
        var from = (long)chunk * Chunk;
        var to = Math.Min(RandomFullCount, from + Chunk);
        for (var index = from; index < to; index++)
        {
            var random = MathBlockBitsSweep.Split((ulong)index + 0x7a3b_91c5ul);
            var a = (uint)random;
            var x = BitConverter.UInt32BitsToSingle(a);
            var n = (random >> 60) == 0ul ? (int)(random >> 8) : (int)((random >> 8) % 701ul) - 350;
            EvalScale32One(a, x, float.IsNaN(x), n, local);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepScale32FullChunk(int chunk, FusedSweepState local)
    {
        var start = (uint)chunk << ChunkShift;
        if (((start >> 23) & 0xffu) != 0xffu)
        {
            if (SweepScale32NonNaNExp<ExpM1>(start)
                || SweepScale32NonNaNExp<ExpP1>(start)
                || SweepScale32NonNaNExp<ExpM23>(start)
                || SweepScale32NonNaNExp<ExpM24>(start)
                || SweepScale32NonNaNExp<ExpM126>(start)
                || SweepScale32NonNaNExp<ExpM127>(start)
                || SweepScale32NonNaNExp<ExpM149>(start)
                || SweepScale32NonNaNExp<ExpP127>(start))
            {
                ReplayScale32Chunk(start, local);
            }

            return;
        }

        SweepScale32SpecialExp<ExpM1>(start, local);
        SweepScale32SpecialExp<ExpP1>(start, local);
        SweepScale32SpecialExp<ExpM23>(start, local);
        SweepScale32SpecialExp<ExpM24>(start, local);
        SweepScale32SpecialExp<ExpM126>(start, local);
        SweepScale32SpecialExp<ExpM127>(start, local);
        SweepScale32SpecialExp<ExpM149>(start, local);
        SweepScale32SpecialExp<ExpP127>(start, local);
    }

    private static Dictionary<string, MathBlockBitsProof> BuildFullScale32()
    {
        var edges = Edges32;
        var scaleEdges = ScaleEdges;
        var merged = new FusedSweepState(S32Count);
        var mergeLock = new Lock();
        _ = Parallel.For(
            0,
            edges.Length,
            SweepParallelOptions,
            static () => new FusedSweepState(S32Count),
            (i, _, local) =>
            {
                var a = edges[i];
                var x = BitConverter.UInt32BitsToSingle(a);
                if (float.IsNaN(x))
                {
                    for (var j = 0; j < scaleEdges.Length; j++)
                        EvalScale32One(a, x, true, scaleEdges[j], local);
                }
                else
                {
                    for (var j = 0; j < scaleEdges.Length; j++)
                        EvalScale32One(a, x, false, scaleEdges[j], local);
                }

                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var randomChunks = (int)((RandomFullCount + Chunk - 1) / Chunk);
        _ = Parallel.For(
            0,
            randomChunks,
            SweepParallelOptions,
            static () => new FusedSweepState(S32Count),
            static (chunk, _, local) =>
            {
                SweepScale32RandomChunk(chunk, local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        const int fullChunks = 1 << (32 - ChunkShift);
        _ = Parallel.For(
            0,
            fullChunks,
            SweepParallelOptions,
            static () => new FusedSweepState(S32Count),
            static (chunk, _, local) =>
            {
                SweepScale32FullChunk(chunk, local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var inputs = ((long)edges.Length * scaleEdges.Length) + RandomFullCount + ((1L << 32) * FullScaleExponents32.Length);
        MathBlockBitsProof Proof(int slot) => new(inputs, merged.Mismatches[slot], merged.NanOnly[slot], merged.First[slot] ?? string.Empty);

        return new Dictionary<string, MathBlockBitsProof>(S32Count, StringComparer.Ordinal)
        {
            ["scaleb/32/legacy"] = Proof(S32Leg),
            ["scaleb/32/hardware"] = Proof(S32Hw),
            ["scaleb/32/hybrid"] = Proof(S32Hyb)
        };
    }

#pragma warning disable CS1718, MA0051 // Intentional x != x self-compare for isnan proof; fused single-pass sweep avoids 17 separate 100M loops
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalUnary64One(ulong a, FusedSweepState state)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var hwIsNaN = double.IsNaN(x);
        var hwIsFinite = double.IsFinite(x);
        var hwIsNeg = double.IsNegative(x);
        var hwIsZero = x == 0.0;

        var diff = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Abs(x)) ^ BitConverter.DoubleToUInt64Bits(Math.Abs(x));
        diff |= BitConverter.DoubleToUInt64Bits(MathBlockBits64.Negate(x)) ^ BitConverter.DoubleToUInt64Bits(-x);
        diff |= (ulong)(long)MathBlockBits64.Sign(x) ^ (ulong)(long)(x > 0 ? 1 : x < 0 ? -1 : 0);

        var truncRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Truncate(x));
        var truncHw = BitConverter.DoubleToUInt64Bits(Math.Truncate(x));
        diff |= (truncRef ^ truncHw) | (truncRef ^ (hwIsNaN ? a : truncHw));

        var floorRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Floor(x));
        var floorHw = BitConverter.DoubleToUInt64Bits(Math.Floor(x));
        diff |= (floorRef ^ floorHw) | (floorRef ^ (hwIsNaN ? a : floorHw));

        var ceilRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Ceiling(x));
        var ceilHw = BitConverter.DoubleToUInt64Bits(Math.Ceiling(x));
        diff |= (ceilRef ^ ceilHw) | (ceilRef ^ (hwIsNaN ? a : ceilHw));

        var roundRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Round(x));
        var roundHw = BitConverter.DoubleToUInt64Bits(Math.Round(x, MidpointRounding.ToEven));
        diff |= (roundRef ^ roundHw) | (roundRef ^ (hwIsNaN ? a : roundHw));

        if (Sse41.IsSupported)
        {
            var xv = Vector128.CreateScalarUnsafe(x);
            diff |= truncRef ^ BitConverter.DoubleToUInt64Bits(Sse41.RoundToZeroScalar(xv).ToScalar());
            diff |= floorRef ^ BitConverter.DoubleToUInt64Bits(Sse41.RoundToNegativeInfinityScalar(xv).ToScalar());
            diff |= ceilRef ^ BitConverter.DoubleToUInt64Bits(Sse41.RoundToPositiveInfinityScalar(xv).ToScalar());
            diff |= roundRef ^ BitConverter.DoubleToUInt64Bits(Sse41.RoundToNearestIntegerScalar(xv).ToScalar());
        }

        var hwILogB = Math.ILogB(x);
        diff |= (ulong)(long)MathBlockBits64.ILogB(x) ^ (ulong)(long)hwILogB;

        var nextUpRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextUp(x));
        var hwBitInc = BitConverter.DoubleToUInt64Bits(Math.BitIncrement(x));
        diff |= nextUpRef ^ hwBitInc;

        var nextDownRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextDown(x));
        var hwBitDec = BitConverter.DoubleToUInt64Bits(Math.BitDecrement(x));
        diff |= nextDownRef ^ hwBitDec;

        var nanRef = MathBlockBits64.IsNaN(x);
        var bDiff = (MathBlockBits64.IsFinite(x) ^ hwIsFinite)
            | (nanRef ^ hwIsNaN) | (nanRef ^ (x != x))
            | (MathBlockBits64.IsInfinity(x) ^ double.IsInfinity(x))
            | (MathBlockBits64.IsSubnormal(x) ^ double.IsSubnormal(x))
            | (MathBlockBits64.IsZero(x) ^ hwIsZero)
            | (MathBlockBits64.IsNegative(x) ^ hwIsNeg);

        var mantissa = MathBlockBits64.Frexp(x, out var exponent);
        bool frexpOk;
        if (!hwIsFinite || hwIsZero)
        {
            frexpOk = BitConverter.DoubleToUInt64Bits(mantissa) == a && exponent == 0;
        }
        else
        {
            var magBits = BitConverter.DoubleToUInt64Bits(Math.Abs(mantissa));
            frexpOk = ((magBits & 0xfff0_0000_0000_0000ul) ^ 0x3fe0_0000_0000_0000ul) == 0ul && double.IsNegative(mantissa) == hwIsNeg
                && BitConverter.DoubleToUInt64Bits(Math.ScaleB(mantissa, exponent)) == a
                && exponent == hwILogB + 1;
        }

        var expField = MathBlockBits64.ExponentField(x);
        var manField = MathBlockBits64.MantissaField(x);
        frexpOk &= expField == (int)((a >> 52) & 0x7ffu) && manField == (a & 0x000f_ffff_ffff_fffful)
            && BitConverter.DoubleToUInt64Bits(MathBlockBits64.Compose(hwIsNeg, expField, manField)) == a
            && (hwIsNaN ? nextUpRef == a : nextUpRef == hwBitInc && nextDownRef == hwBitDec);

        if ((diff | (bDiff ? 1ul : 0ul) | (frexpOk ? 0ul : 1ul)) != 0ul)
            RecordUnary64Mismatch(a, (diff | (bDiff ? 1ul : 0ul)) != 0ul, !frexpOk, state);
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void RecordUnary64Mismatch(ulong a, bool checkOps, bool checkFrexp, FusedSweepState state)
    {
        if (checkOps)
        {
            var x = BitConverter.UInt64BitsToDouble(a);
            var hwIsNaN = double.IsNaN(x);

            CheckSlot64(state, U64AbsHw, a, 0ul, BitConverter.DoubleToUInt64Bits(MathBlockBits64.Abs(x)), BitConverter.DoubleToUInt64Bits(Math.Abs(x)), true);
            CheckSlot64(state, U64NegHw, a, 0ul, BitConverter.DoubleToUInt64Bits(MathBlockBits64.Negate(x)), BitConverter.DoubleToUInt64Bits(-x), true);
            CheckSlot64(state, U64SignArith, a, 0ul, (ulong)(long)MathBlockBits64.Sign(x), (ulong)(long)(x > 0 ? 1 : x < 0 ? -1 : 0), false);

            var truncRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Truncate(x));
            var truncHw = BitConverter.DoubleToUInt64Bits(Math.Truncate(x));
            CheckSlot64(state, U64TruncHw, a, 0ul, truncRef, truncHw, true);
            CheckSlot64(state, U64TruncHyb, a, 0ul, truncRef, hwIsNaN ? a : truncHw, true);

            var floorRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Floor(x));
            var floorHw = BitConverter.DoubleToUInt64Bits(Math.Floor(x));
            CheckSlot64(state, U64FloorHw, a, 0ul, floorRef, floorHw, true);
            CheckSlot64(state, U64FloorHyb, a, 0ul, floorRef, hwIsNaN ? a : floorHw, true);

            var ceilRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Ceiling(x));
            var ceilHw = BitConverter.DoubleToUInt64Bits(Math.Ceiling(x));
            CheckSlot64(state, U64CeilHw, a, 0ul, ceilRef, ceilHw, true);
            CheckSlot64(state, U64CeilHyb, a, 0ul, ceilRef, hwIsNaN ? a : ceilHw, true);

            var roundRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Round(x));
            var roundHw = BitConverter.DoubleToUInt64Bits(Math.Round(x, MidpointRounding.ToEven));
            CheckSlot64(state, U64RoundHw, a, 0ul, roundRef, roundHw, true);
            CheckSlot64(state, U64RoundHyb, a, 0ul, roundRef, hwIsNaN ? a : roundHw, true);

            if (Sse41.IsSupported)
            {
                var xv = Vector128.CreateScalarUnsafe(x);
                CheckSlot64(state, U64TruncIntr, a, 0ul, truncRef, BitConverter.DoubleToUInt64Bits(Sse41.RoundToZeroScalar(xv).ToScalar()), true);
                CheckSlot64(state, U64FloorIntr, a, 0ul, floorRef, BitConverter.DoubleToUInt64Bits(Sse41.RoundToNegativeInfinityScalar(xv).ToScalar()), true);
                CheckSlot64(state, U64CeilIntr, a, 0ul, ceilRef, BitConverter.DoubleToUInt64Bits(Sse41.RoundToPositiveInfinityScalar(xv).ToScalar()), true);
                CheckSlot64(state, U64RoundIntr, a, 0ul, roundRef, BitConverter.DoubleToUInt64Bits(Sse41.RoundToNearestIntegerScalar(xv).ToScalar()), true);
            }

            CheckSlot64(state, U64IlogbHw, a, 0ul, (ulong)(long)MathBlockBits64.ILogB(x), (ulong)(long)Math.ILogB(x), false);
            CheckSlot64(state, U64IsFinHw, a, 0ul, MathBlockBits64.IsFinite(x) ? 1ul : 0ul, double.IsFinite(x) ? 1ul : 0ul, false);

            var nanRef = MathBlockBits64.IsNaN(x) ? 1ul : 0ul;
            CheckSlot64(state, U64IsNaNHw, a, 0ul, nanRef, hwIsNaN ? 1ul : 0ul, false);
            CheckSlot64(state, U64IsNaNSelf, a, 0ul, nanRef, (x != x) ? 1ul : 0ul, false);

            CheckSlot64(state, U64NextUpHw, a, 0ul, BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextUp(x)), BitConverter.DoubleToUInt64Bits(Math.BitIncrement(x)), true);
            CheckSlot64(state, U64NextDownHw, a, 0ul, BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextDown(x)), BitConverter.DoubleToUInt64Bits(Math.BitDecrement(x)), true);
            CheckSlot64(state, U64IsInfHw, a, 0ul, MathBlockBits64.IsInfinity(x) ? 1ul : 0ul, double.IsInfinity(x) ? 1ul : 0ul, false);
            CheckSlot64(state, U64IsSubHw, a, 0ul, MathBlockBits64.IsSubnormal(x) ? 1ul : 0ul, double.IsSubnormal(x) ? 1ul : 0ul, false);
            CheckSlot64(state, U64IsZeroHw, a, 0ul, MathBlockBits64.IsZero(x) ? 1ul : 0ul, (x == 0.0) ? 1ul : 0ul, false);
            CheckSlot64(state, U64IsNegHw, a, 0ul, MathBlockBits64.IsNegative(x) ? 1ul : 0ul, double.IsNegative(x) ? 1ul : 0ul, false);
        }

        if (checkFrexp)
        {
            state.FrexpBad++;
            state.FrexpFirst ??= a.ToString("x16", CultureInfo.InvariantCulture);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepUnary64Chunk(int chunk, FusedSweepState local)
    {
        var from = (long)chunk * Chunk;
        var to = Math.Min(RandomFullCount, from + Chunk);
        for (var index = from; index < to; index++)
            EvalUnary64One(MathBlockBitsSweep.Pattern64((ulong)index), local);
    }

    private static UnarySweepResult BuildFullUnary64()
    {
        var edges = Edges64;
        var merged = new FusedSweepState(U64Count);
        for (var i = 0; i < edges.Length; i++)
            EvalUnary64One(edges[i], merged);

        var chunks = (int)((RandomFullCount + Chunk - 1) / Chunk);
        var mergeLock = new Lock();
        _ = Parallel.For(
            0,
            chunks,
            SweepParallelOptions,
            static () => new FusedSweepState(U64Count),
            static (chunk, _, local) =>
            {
                SweepUnary64Chunk(chunk, local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var inputs = (long)edges.Length + RandomFullCount;
        MathBlockBitsProof Proof(int slot) => new(inputs, merged.Mismatches[slot], merged.NanOnly[slot], merged.First[slot] ?? string.Empty);

        var map = new Dictionary<string, MathBlockBitsProof>(U64Count, StringComparer.Ordinal)
        {
            ["abs/64/hardware"] = Proof(U64AbsHw),
            ["neg/64/hardware"] = Proof(U64NegHw),
            ["sign/64/arithmetic"] = Proof(U64SignArith),
            ["trunc/64/hardware"] = Proof(U64TruncHw),
            ["trunc/64/hybrid"] = Proof(U64TruncHyb),
            ["floor/64/hardware"] = Proof(U64FloorHw),
            ["floor/64/hybrid"] = Proof(U64FloorHyb),
            ["ceil/64/hardware"] = Proof(U64CeilHw),
            ["ceil/64/hybrid"] = Proof(U64CeilHyb),
            ["round/64/hardware"] = Proof(U64RoundHw),
            ["round/64/hybrid"] = Proof(U64RoundHyb),
            ["ilogb/64/hardware"] = Proof(U64IlogbHw),
            ["isfinite/64/hardware"] = Proof(U64IsFinHw),
            ["isnan/64/hardware"] = Proof(U64IsNaNHw),
            ["isnan/64/selfcompare"] = Proof(U64IsNaNSelf),
            ["nextup/64/hardware"] = Proof(U64NextUpHw),
            ["nextdown/64/hardware"] = Proof(U64NextDownHw),
            ["isinfinity/64/hardware"] = Proof(U64IsInfHw),
            ["issubnormal/64/hardware"] = Proof(U64IsSubHw),
            ["iszero/64/hardware"] = Proof(U64IsZeroHw),
            ["isnegative/64/hardware"] = Proof(U64IsNegHw)
        };
        if (Sse41.IsSupported)
        {
            map["trunc/64/intrinsic"] = Proof(U64TruncIntr);
            map["floor/64/intrinsic"] = Proof(U64FloorIntr);
            map["ceil/64/intrinsic"] = Proof(U64CeilIntr);
            map["round/64/intrinsic"] = Proof(U64RoundIntr);
        }

        return new UnarySweepResult(map, merged.FrexpBad, merged.FrexpFirst ?? string.Empty);
    }
#pragma warning restore CS1718, MA0051

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalBinary64One(ulong a, ulong b, FusedSweepState state)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var y = BitConverter.UInt64BitsToDouble(b);
        var anyNaN = double.IsNaN(x) || double.IsNaN(y);

        var diff = BitConverter.DoubleToUInt64Bits(MathBlockBits64.CopySign(x, y)) ^ BitConverter.DoubleToUInt64Bits(Math.CopySign(x, y));

        var minRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Min(x, y));
        var minHw = BitConverter.DoubleToUInt64Bits(Math.Min(x, y));
        diff |= (minRef ^ minHw) | (minRef ^ (anyNaN ? MathBlockBits64.CanonicalNaNBits : minHw));

        var maxRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Max(x, y));
        var maxHw = BitConverter.DoubleToUInt64Bits(Math.Max(x, y));
        diff |= (maxRef ^ maxHw) | (maxRef ^ (anyNaN ? MathBlockBits64.CanonicalNaNBits : maxHw));

        var bDiff = (MathBlockBits64.Equal(x, y) ^ (x == y))
            | (MathBlockBits64.Less(x, y) ^ (x < y))
            | (MathBlockBits64.LessOrEqual(x, y) ^ (x <= y));

        if ((diff | (bDiff ? 1ul : 0ul)) != 0ul)
            RecordBinary64Mismatch(a, b, state);
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void RecordBinary64Mismatch(ulong a, ulong b, FusedSweepState state)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var y = BitConverter.UInt64BitsToDouble(b);
        var anyNaN = double.IsNaN(x) || double.IsNaN(y);

        CheckSlot64(state, B64CopyHw, a, b, BitConverter.DoubleToUInt64Bits(MathBlockBits64.CopySign(x, y)), BitConverter.DoubleToUInt64Bits(Math.CopySign(x, y)), true);

        var minRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Min(x, y));
        var minHw = BitConverter.DoubleToUInt64Bits(Math.Min(x, y));
        CheckSlot64(state, B64MinHw, a, b, minRef, minHw, true);
        CheckSlot64(state, B64MinHyb, a, b, minRef, anyNaN ? MathBlockBits64.CanonicalNaNBits : minHw, true);

        var maxRef = BitConverter.DoubleToUInt64Bits(MathBlockBits64.Max(x, y));
        var maxHw = BitConverter.DoubleToUInt64Bits(Math.Max(x, y));
        CheckSlot64(state, B64MaxHw, a, b, maxRef, maxHw, true);
        CheckSlot64(state, B64MaxHyb, a, b, maxRef, anyNaN ? MathBlockBits64.CanonicalNaNBits : maxHw, true);

        CheckSlot64(state, B64EqHw, a, b, MathBlockBits64.Equal(x, y) ? 1ul : 0ul, (x == y) ? 1ul : 0ul, false);
        CheckSlot64(state, B64LtHw, a, b, MathBlockBits64.Less(x, y) ? 1ul : 0ul, (x < y) ? 1ul : 0ul, false);
        CheckSlot64(state, B64LeHw, a, b, MathBlockBits64.LessOrEqual(x, y) ? 1ul : 0ul, (x <= y) ? 1ul : 0ul, false);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepBinary64RandomChunk(int chunk, FusedSweepState local)
    {
        var from = (long)chunk * Chunk;
        var to = Math.Min(RandomFullCount, from + Chunk);
        for (var index = from; index < to; index++)
        {
            var a = MathBlockBitsSweep.Pattern64((ulong)index);
            var b = Partner64(a, MathBlockBitsSweep.Split((ulong)index + 0x1357_9bdful));
            EvalBinary64One(a, b, local);
        }
    }

    private static Dictionary<string, MathBlockBitsProof> BuildFullBinary64()
    {
        var matrix = Edges64.Where((_, position) => position % 29 == 0).ToArray();
        var merged = new FusedSweepState(B64Count);
        for (var i = 0; i < matrix.Length; i++)
        {
            var a = matrix[i];
            for (var j = 0; j < matrix.Length; j++)
                EvalBinary64One(a, matrix[j], merged);
        }

        var chunks = (int)((RandomFullCount + Chunk - 1) / Chunk);
        var mergeLock = new Lock();
        _ = Parallel.For(
            0,
            chunks,
            SweepParallelOptions,
            static () => new FusedSweepState(B64Count),
            static (chunk, _, local) =>
            {
                SweepBinary64RandomChunk(chunk, local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var inputs = ((long)matrix.Length * matrix.Length) + RandomFullCount;
        MathBlockBitsProof Proof(int slot) => new(inputs, merged.Mismatches[slot], merged.NanOnly[slot], merged.First[slot] ?? string.Empty);

        return new Dictionary<string, MathBlockBitsProof>(B64Count, StringComparer.Ordinal)
        {
            ["copysign/64/hardware"] = Proof(B64CopyHw),
            ["min/64/hardware"] = Proof(B64MinHw),
            ["min/64/hybrid"] = Proof(B64MinHyb),
            ["max/64/hardware"] = Proof(B64MaxHw),
            ["max/64/hybrid"] = Proof(B64MaxHyb),
            ["equal/64/hardware"] = Proof(B64EqHw),
            ["less/64/hardware"] = Proof(B64LtHw),
            ["lessorequal/64/hardware"] = Proof(B64LeHw)
        };
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalScale64One(ulong a, int exp, FusedSweepState state)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var hwIsNaN = double.IsNaN(x);
        var r = BitConverter.DoubleToUInt64Bits(MathBlockBits64.ScaleB(x, exp));
        var hw = BitConverter.DoubleToUInt64Bits(Math.ScaleB(x, exp));
        var hyb = hwIsNaN ? a : hw;
        if (((r ^ hw) | (r ^ hyb)) != 0ul)
        {
            var b = (ulong)(uint)exp;
            CheckSlot64(state, S64Hw, a, b, r, hw, true);
            CheckSlot64(state, S64Hyb, a, b, r, hyb, true);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void SweepScale64RandomChunk(int chunk, FusedSweepState local)
    {
        var from = (long)chunk * Chunk;
        var to = Math.Min(RandomFullCount, from + Chunk);
        for (var index = from; index < to; index++)
        {
            var a = MathBlockBitsSweep.Pattern64((ulong)index);
            var random = MathBlockBitsSweep.Split((ulong)index + 0x2468_ace0ul);
            var n = (random >> 60) == 0ul ? (int)(random >> 8) : MathBlockBitsSweep.ScaleExponent64(random);
            EvalScale64One(a, n, local);
        }
    }

    private static Dictionary<string, MathBlockBitsProof> BuildFullScale64()
    {
        var scaleMatrix = Edges64.Where((_, position) => position % 13 == 0).ToArray();
        var scaleEdges = ScaleEdges;
        var merged = new FusedSweepState(S64Count);
        var mergeLock = new Lock();
        _ = Parallel.For(
            0,
            scaleMatrix.Length,
            SweepParallelOptions,
            static () => new FusedSweepState(S64Count),
            (i, _, local) =>
            {
                var a = scaleMatrix[i];
                for (var j = 0; j < scaleEdges.Length; j++)
                    EvalScale64One(a, scaleEdges[j], local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var chunks = (int)((RandomFullCount + Chunk - 1) / Chunk);
        _ = Parallel.For(
            0,
            chunks,
            SweepParallelOptions,
            static () => new FusedSweepState(S64Count),
            static (chunk, _, local) =>
            {
                SweepScale64RandomChunk(chunk, local);
                return local;
            },
            local =>
            {
                lock (mergeLock)
                    local.MergeInto(merged);
            });

        var inputs = ((long)scaleMatrix.Length * scaleEdges.Length) + RandomFullCount;
        MathBlockBitsProof Proof(int slot) => new(inputs, merged.Mismatches[slot], merged.NanOnly[slot], merged.First[slot] ?? string.Empty);

        return new Dictionary<string, MathBlockBitsProof>(S64Count, StringComparer.Ordinal)
        {
            ["scaleb/64/hardware"] = Proof(S64Hw),
            ["scaleb/64/hybrid"] = Proof(S64Hyb)
        };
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
