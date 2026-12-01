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

    /// <summary>Gets the single-precision edge patterns: zeros, subnormals, the neighbours of every power of two, halves, integers around 2^23 and 2^24, infinities and NaNs of both signs.</summary>
    internal static IReadOnlyList<uint> SingleEdges => Edges32;

    /// <summary>Gets the double-precision edge patterns.</summary>
    internal static IReadOnlyList<ulong> DoubleEdges => Edges64;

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

    // The exponents of a scaling: every one in the range where a single result is normal, subnormal or lost, the powers of two around the limits, and the int extremes.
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

    // One range of tuples; GetB maps a first operand to the second one.
    private static void Run32<TReference, TCandidate>(Tally tally, MathBlockBitsResult result, long from, long to, Func<long, (uint A, uint B)> tuple)
        where TReference : MathBlockBitsCandidates.IOp32
        where TCandidate : MathBlockBitsCandidates.IOp32
    {
        long mismatches = 0;
        long nan = 0;
        string? first = null;
        for (var index = from; index < to; index++)
        {
            var (a, b) = tuple(index);
            var reference = TReference.Apply(a, b);
            var candidate = TCandidate.Apply(a, b);
            if (reference == candidate)
                continue;
            mismatches++;
            if (result == MathBlockBitsResult.Float && IsNaN32(reference) && IsNaN32(candidate))
                nan++;
            first ??= Describe32("mismatch", a, b, reference, candidate);
        }

        tally.Add(to - from, mismatches, nan, first);
    }

    private static void Run64<TReference, TCandidate>(Tally tally, MathBlockBitsResult result, long from, long to, Func<long, (ulong A, ulong B)> tuple)
        where TReference : MathBlockBitsCandidates.IOp64
        where TCandidate : MathBlockBitsCandidates.IOp64
    {
        long mismatches = 0;
        long nan = 0;
        string? first = null;
        for (var index = from; index < to; index++)
        {
            var (a, b) = tuple(index);
            var reference = TReference.Apply(a, b);
            var candidate = TCandidate.Apply(a, b);
            if (reference == candidate)
                continue;
            mismatches++;
            if (result == MathBlockBitsResult.Float && IsNaN64(reference) && IsNaN64(candidate))
                nan++;
            first ??= Describe64("mismatch", a, b, reference, candidate);
        }

        tally.Add(to - from, mismatches, nan, first);
    }

    private static void Parallel32<TReference, TCandidate>(Tally tally, MathBlockBitsResult result, long count, Func<long, (uint A, uint B)> tuple)
        where TReference : MathBlockBitsCandidates.IOp32
        where TCandidate : MathBlockBitsCandidates.IOp32
    {
        var chunks = (int)((count + Chunk - 1) / Chunk);
        _ = Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = Environment.ProcessorCount }, chunk =>
            Run32<TReference, TCandidate>(tally, result, (long)chunk * Chunk, Math.Min(count, ((long)chunk + 1) * Chunk), tuple));
    }

    private static void Parallel64<TReference, TCandidate>(Tally tally, MathBlockBitsResult result, long count, Func<long, (ulong A, ulong B)> tuple)
        where TReference : MathBlockBitsCandidates.IOp64
        where TCandidate : MathBlockBitsCandidates.IOp64
    {
        var chunks = (int)((count + Chunk - 1) / Chunk);
        _ = Parallel.For(0, chunks, new ParallelOptions { MaxDegreeOfParallelism = Environment.ProcessorCount }, chunk =>
            Run64<TReference, TCandidate>(tally, result, (long)chunk * Chunk, Math.Min(count, ((long)chunk + 1) * Chunk), tuple));
    }

    // The second operand of a random pair: uniform bits, a one-bit change of the first operand, or an edge pattern.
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

    /// <summary>Proves a single-precision candidate against the reference.</summary>
    internal static MathBlockBitsProof Prove32<TReference, TCandidate>(MathBlockBitsMode mode, MathBlockBitsKind kind, MathBlockBitsResult result)
        where TReference : MathBlockBitsCandidates.IOp32
        where TCandidate : MathBlockBitsCandidates.IOp32
    {
        var tally = new Tally();
        var full = mode == MathBlockBitsMode.Full;
        var edges = Edges32;
        switch (kind)
        {
            case MathBlockBitsKind.Unary:
                Run32<TReference, TCandidate>(tally, result, 0, edges.Length, index => (edges[index], 0u));
                if (full)
                    Parallel32<TReference, TCandidate>(tally, result, 1L << 32, index => ((uint)index, 0u));
                else
                    Parallel32<TReference, TCandidate>(tally, result, 1L << 20, index => ((uint)((ulong)index * 0x9e37_79b1ul), 0u));
                break;
            case MathBlockBitsKind.Binary:
                Run32<TReference, TCandidate>(tally, result, 0, (long)edges.Length * edges.Length, index => (edges[(int)(index / edges.Length)], edges[(int)(index % edges.Length)]));
                Parallel32<TReference, TCandidate>(tally, result, full ? 100_000_000L : 1_000_000L, index =>
                {
                    var random = MathBlockBitsSweep.Split((ulong)index + 0x51ed_270bul);
                    var a = (uint)(random >> 20) ^ (uint)(random << 3);
                    return (a, Partner32(a, MathBlockBitsSweep.Split(random)));
                });
                break;
            default:
                // Every edge value with every exponent of the edge list, then random operands with exponents around the limits and over the whole int range.
                Run32<TReference, TCandidate>(tally, result, 0, (long)edges.Length * ScaleEdges.Length, index => (edges[(int)(index / ScaleEdges.Length)], (uint)ScaleEdges[(int)(index % ScaleEdges.Length)]));
                Parallel32<TReference, TCandidate>(tally, result, full ? 100_000_000L : 1_000_000L, index =>
                {
                    var random = MathBlockBitsSweep.Split((ulong)index + 0x7a3b_91c5ul);
                    var n = (random >> 60) == 0ul ? (int)(random >> 8) : (int)((random >> 8) % 701ul) - 350;
                    return ((uint)random, (uint)n);
                });
                if (full)
                {
                    foreach (var n in new[] { -1, 1, -23, -24, -126, -127, -149, 127 })
                        Parallel32<TReference, TCandidate>(tally, result, 1L << 32, index => ((uint)index, (uint)n));
                }

                break;
        }

        return tally.Done();
    }

    /// <summary>Proves a double-precision candidate against the reference.</summary>
    internal static MathBlockBitsProof Prove64<TReference, TCandidate>(MathBlockBitsMode mode, MathBlockBitsKind kind, MathBlockBitsResult result)
        where TReference : MathBlockBitsCandidates.IOp64
        where TCandidate : MathBlockBitsCandidates.IOp64
    {
        var tally = new Tally();
        var full = mode == MathBlockBitsMode.Full;
        var edges = Edges64;
        var count = full ? 100_000_000L : 1_000_000L;
        switch (kind)
        {
            case MathBlockBitsKind.Unary:
                Run64<TReference, TCandidate>(tally, result, 0, edges.Length, index => (edges[index], 0ul));
                Parallel64<TReference, TCandidate>(tally, result, count, index => (MathBlockBitsSweep.Pattern64((ulong)index), 0ul));
                break;
            case MathBlockBitsKind.Binary:
                // The matrix of the specials and the neighbours of the powers of two near one, then random pairs.
                var matrix = edges.Where((_, position) => position % 29 == 0).ToArray();
                Run64<TReference, TCandidate>(tally, result, 0, (long)matrix.Length * matrix.Length, index => (matrix[(int)(index / matrix.Length)], matrix[(int)(index % matrix.Length)]));
                Parallel64<TReference, TCandidate>(tally, result, count, index =>
                {
                    var a = MathBlockBitsSweep.Pattern64((ulong)index);
                    return (a, Partner64(a, MathBlockBitsSweep.Split((ulong)index + 0x1357_9bdful)));
                });
                break;
            default:
                var scaleMatrix = edges.Where((_, position) => position % 13 == 0).ToArray();
                Run64<TReference, TCandidate>(tally, result, 0, (long)scaleMatrix.Length * ScaleEdges.Length, index => (scaleMatrix[(int)(index / ScaleEdges.Length)], (ulong)(uint)ScaleEdges[(int)(index % ScaleEdges.Length)]));
                Parallel64<TReference, TCandidate>(tally, result, count, index =>
                {
                    var a = MathBlockBitsSweep.Pattern64((ulong)index);
                    var random = MathBlockBitsSweep.Split((ulong)index + 0x2468_ace0ul);
                    var n = (random >> 60) == 0ul ? (int)(random >> 8) : MathBlockBitsSweep.ScaleExponent64(random);
                    return (a, (ulong)(uint)n);
                });
                break;
        }

        return tally.Done();
    }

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
