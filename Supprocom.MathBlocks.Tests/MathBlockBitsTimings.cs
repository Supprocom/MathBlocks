using System.Diagnostics;
using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The CoreCLR timing of the bit-level functions: nanoseconds per element of a loop over large arrays, specialised over the implementation so the JIT inlines it, best of
/// several repetitions. The two datasets are values of the sizes a series holds and uniformly random bit patterns; the choice table keeps the slower of the two, so a
/// choice does not depend on the data (the owner's consistency rule).
/// </summary>
internal static class MathBlockBitsTimings
{
    internal const int Elements = 1 << 20;
    private const int Repetitions = 9;

    private static readonly Dictionary<(int, MathBlockBitsDataset, MathBlockBitsKind), (ulong[] A, ulong[] B)> Cache = [];

    /// <summary>The loop with nothing in it but the loads and the store, as a baseline.</summary>
    internal readonly struct Identity32 : MathBlockBitsCandidates.IOp32
    {
        public static uint Apply(uint a, uint b) => a ^ b;
    }

    /// <summary>The loop with nothing in it but the loads and the store, as a baseline.</summary>
    internal readonly struct Identity64 : MathBlockBitsCandidates.IOp64
    {
        public static ulong Apply(ulong a, ulong b) => a ^ b;
    }

    private static (ulong[] A, ulong[] B) Data(int bits, MathBlockBitsDataset dataset, MathBlockBitsKind kind)
    {
        lock (Cache)
        {
            if (Cache.TryGetValue((bits, dataset, kind), out var cached))
                return cached;
            var a = new ulong[Elements];
            var b = new ulong[Elements];
            var state = 0x5eed_0000ul + (ulong)bits;
            for (var index = 0; index < Elements; index++)
            {
                if (dataset == MathBlockBitsDataset.Uniform)
                {
                    var r1 = MathBlockBitsSweep.Split(state++);
                    var r2 = MathBlockBitsSweep.Split(state++);
                    a[index] = bits == 32 ? (uint)r1 : r1;
                    b[index] = kind == MathBlockBitsKind.Scale
                        ? (ulong)(uint)((int)((r2 >> 8) % 601ul) - 300)
                        : bits == 32 ? (uint)r2 : r2;
                }
                else
                {
                    a[index] = Typical(bits, ref state);
                    b[index] = kind == MathBlockBitsKind.Scale
                        ? (ulong)(uint)((int)((MathBlockBitsSweep.Split(state++) >> 8) % 17ul) - 8)
                        : Typical(bits, ref state);
                }
            }

            Cache[(bits, dataset, kind)] = (a, b);
            return (a, b);
        }
    }

    // A value like the ones a series holds: a mantissa in [-1, 1) times a power of ten from 1e-3 to 1e4, so fractions and integers of every small exponent occur.
    private static ulong Typical(int bits, ref ulong state)
    {
        var random = MathBlockBitsSweep.Split(state++);
        var mantissa = (((random >> 11) & 0x1f_ffff_ffff_fffful) / 9007199254740992.0 * 2.0) - 1.0;
        var scale = Math.Pow(10.0, ((int)((random >> 3) & 7ul)) - 3);
        var value = mantissa * scale;
        return bits == 32 ? BitConverter.SingleToUInt32Bits((float)value) : BitConverter.DoubleToUInt64Bits(value);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void Loop32<TOp>(ulong[] a, ulong[] b, uint[] result)
        where TOp : MathBlockBitsCandidates.IOp32
    {
        for (var index = 0; index < result.Length; index++)
            result[index] = TOp.Apply((uint)a[index], (uint)b[index]);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void Loop64<TOp>(ulong[] a, ulong[] b, ulong[] result)
        where TOp : MathBlockBitsCandidates.IOp64
    {
        for (var index = 0; index < result.Length; index++)
            result[index] = TOp.Apply(a[index], b[index]);
    }

    /// <summary>Times a single-precision implementation in nanoseconds per element.</summary>
    internal static double Time32<TOp>(MathBlockBitsDataset dataset, MathBlockBitsKind kind)
        where TOp : MathBlockBitsCandidates.IOp32
    {
        var (a, b) = Data(32, dataset, kind);
        var result = new uint[Elements];
        Loop32<TOp>(a, b, result);
        var best = double.MaxValue;
        for (var repetition = 0; repetition < Repetitions; repetition++)
        {
            var watch = Stopwatch.StartNew();
            for (var inner = 0; inner < 8; inner++)
                Loop32<TOp>(a, b, result);
            watch.Stop();
            best = Math.Min(best, watch.Elapsed.TotalMilliseconds * 1_000_000.0 / (8.0 * Elements));
        }

        GC.KeepAlive(result);
        return best;
    }

    /// <summary>Times a double-precision implementation in nanoseconds per element.</summary>
    internal static double Time64<TOp>(MathBlockBitsDataset dataset, MathBlockBitsKind kind)
        where TOp : MathBlockBitsCandidates.IOp64
    {
        var (a, b) = Data(64, dataset, kind);
        var result = new ulong[Elements];
        Loop64<TOp>(a, b, result);
        var best = double.MaxValue;
        for (var repetition = 0; repetition < Repetitions; repetition++)
        {
            var watch = Stopwatch.StartNew();
            for (var inner = 0; inner < 8; inner++)
                Loop64<TOp>(a, b, result);
            watch.Stop();
            best = Math.Min(best, watch.Elapsed.TotalMilliseconds * 1_000_000.0 / (8.0 * Elements));
        }

        GC.KeepAlive(result);
        return best;
    }
}
