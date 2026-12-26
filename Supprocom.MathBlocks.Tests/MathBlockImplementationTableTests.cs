using System.Reflection;
using System.Text.Json;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Holds the checked-in implementation choice table and the library's primitives to their rules: every row names an implementation that exists and passes a sample of its proof,
/// and the primitives that dispatch on the table give the original single-precision primitives' bits, on the edge list and on a sample (every pattern in the exhaustive category).
/// </summary>
public sealed class MathBlockImplementationTableTests
{
    private static string TablePath() =>
        Path.Combine(MathBlockBitsDeviceSourceTests.FindRepositoryRoot(), "Supprocom.MathBlocks", "Core", "Bits", "MathBlockImplementationChoices.json");

    /// <summary>Verifies every row of the table names an implementation that exists for its function and precision, and that the implementation passes a sample of its proof.</summary>
    [Fact]
    public void EveryRowNamesAProvenImplementation()
    {
        using var document = JsonDocument.Parse(File.ReadAllText(TablePath()));
        var rows = document.RootElement.GetProperty("rows").EnumerateArray().ToArray();
        Assert.NotEmpty(rows);
        foreach (var row in rows)
        {
            var function = row.GetProperty("function").GetString()!;
            var precision = row.GetProperty("precision").GetString()!;
            var route = row.GetProperty("route").GetString()!;
            var choice = row.GetProperty("choice").GetString()!;
            Assert.Contains(route, new[] { "coreclr", "device-native", "device-soft" }, StringComparer.Ordinal);
            if (!string.Equals(route, "coreclr", StringComparison.Ordinal))
                continue;
            var bits = string.Equals(precision, "single", StringComparison.Ordinal) ? 32 : 64;
            var proofCase = Assert.Single(MathBlockBitsProofCases.All, item =>
                string.Equals(item.Function, function, StringComparison.Ordinal) && item.Bits == bits &&
                string.Equals(item.Candidate, choice, StringComparison.OrdinalIgnoreCase));
            Assert.True(proofCase.Available, $"{function}/{precision}: {choice} is not available on this machine.");
            var proof = proofCase.Prove(MathBlockBitsMode.Fast);
            Assert.True(proof.Mismatches == 0, $"{proofCase.Name}: {proof.Mismatches} of {proof.Inputs} differ. {proof.First}");
        }
    }

    /// <summary>Verifies the primitives of the library give the original primitives' bits on the edge list and a sample, whatever the table chooses.</summary>
    [Fact]
    public void TheLibraryPrimitivesEqualTheOriginalOnASample() => CompareWithTheOriginal(1L << 22);

    /// <summary>Verifies the same over every single-precision pattern.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void TheLibraryPrimitivesEqualTheOriginalOnEveryPattern() => CompareWithTheOriginal(1L << 32);

    private static void CompareWithTheOriginal(long count)
    {
        var primitives = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockPrimitives", throwOnError: true)!;
        CompareAllUnary(primitives, count);
        CompareAllBinary(primitives, count);
        CompareScale(primitives, typeof(MathBlockLegacySinglePrimitives), count);
    }

    private static IntPtr FunctionPointer(Type type, string name, params Type[] parameters)
    {
        var method = type.GetMethod(name, BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic, parameters)!;
        System.Runtime.CompilerServices.RuntimeHelpers.PrepareMethod(method.MethodHandle);
        return method.MethodHandle.GetFunctionPointer();
    }

#pragma warning disable MA0051 // Fused single pass over all 2^32 single bit patterns for all 9 unary primitives
    private static unsafe void CompareAllUnary(Type library, long count)
    {
        var pAbs = (delegate*<float, float>)FunctionPointer(library, "Abs", typeof(float));
        var pTrunc = (delegate*<float, float>)FunctionPointer(library, "Truncate", typeof(float));
        var pFloor = (delegate*<float, float>)FunctionPointer(library, "Floor", typeof(float));
        var pCeil = (delegate*<float, float>)FunctionPointer(library, "Ceiling", typeof(float));
        var pRound = (delegate*<float, float>)FunctionPointer(library, "Round", typeof(float));
        var pIlogb = (delegate*<float, int>)FunctionPointer(library, "ILogB", typeof(float));
        var pSign = (delegate*<float, int>)FunctionPointer(library, "Sign", typeof(float));
        var pIsFinite = (delegate*<float, bool>)FunctionPointer(library, "IsFinite", typeof(float));
        var pIsNaN = (delegate*<float, bool>)FunctionPointer(library, "IsNaN", typeof(float));
        var bad = 0L;
        var first = string.Empty;
        var full = count == 1L << 32;

        void CheckSlow(uint pattern)
        {
            var x = BitConverter.UInt32BitsToSingle(pattern);
            void CheckSingle(string name, float leftValue, float rightValue)
            {
                var left = BitConverter.SingleToUInt32Bits(leftValue);
                var right = BitConverter.SingleToUInt32Bits(rightValue);
                if (left != right && Interlocked.Increment(ref bad) == 1)
                    first = $"{name}({pattern:x8}): library {left:x8}, original {right:x8}";
            }
            CheckSingle("Abs", pAbs(x), MathBlockLegacySinglePrimitives.Abs(x));
            CheckSingle("Truncate", pTrunc(x), MathBlockLegacySinglePrimitives.Truncate(x));
            CheckSingle("Floor", pFloor(x), MathBlockLegacySinglePrimitives.Floor(x));
            CheckSingle("Ceiling", pCeil(x), MathBlockLegacySinglePrimitives.Ceiling(x));
            CheckSingle("Round", pRound(x), MathBlockLegacySinglePrimitives.Round(x));
            var li = pIlogb(x);
            var ri = MathBlockLegacySinglePrimitives.ILogB(x);
            if (li != ri && Interlocked.Increment(ref bad) == 1)
                first = $"ILogB({pattern:x8}): library {li:x8}, original {ri:x8}";
            var ls = pSign(x);
            var rs = MathBlockLegacySinglePrimitives.Sign(x);
            if (ls != rs && Interlocked.Increment(ref bad) == 1)
                first = $"Sign({pattern:x8}): library {ls:x8}, original {rs:x8}";
            if (pIsFinite(x) != MathBlockLegacySinglePrimitives.IsFinite(x) && Interlocked.Increment(ref bad) == 1)
                first = $"IsFinite({pattern:x8}) differs";
            if (pIsNaN(x) != MathBlockLegacySinglePrimitives.IsNaN(x) && Interlocked.Increment(ref bad) == 1)
                first = $"IsNaN({pattern:x8}) differs";
        }

        foreach (var edge in MathBlockBitsSweeps.SingleEdges)
            CheckSlow(edge);

        _ = Parallel.For(0, (int)(count >> 20), chunk =>
        {
            var start = (uint)chunk << 20;
            if (!full)
            {
                var baseIndex = (long)chunk << 20;
                for (var offset = 0L; offset < (1L << 20); offset++)
                {
                    var pattern = (uint)((ulong)(baseIndex | offset) * 0x9e37_79b1ul);
                    var x = BitConverter.UInt32BitsToSingle(pattern);
                    var diff =
                        (BitConverter.SingleToUInt32Bits(pAbs(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Abs(x))) |
                        (BitConverter.SingleToUInt32Bits(pTrunc(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Truncate(x))) |
                        (BitConverter.SingleToUInt32Bits(pFloor(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Floor(x))) |
                        (BitConverter.SingleToUInt32Bits(pCeil(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Ceiling(x))) |
                        (BitConverter.SingleToUInt32Bits(pRound(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Round(x))) |
                        (uint)(pIlogb(x) ^ MathBlockLegacySinglePrimitives.ILogB(x)) |
                        (uint)(pSign(x) ^ MathBlockLegacySinglePrimitives.Sign(x)) |
                        (uint)((pIsFinite(x) ? 1 : 0) ^ (MathBlockLegacySinglePrimitives.IsFinite(x) ? 1 : 0)) |
                        (uint)((pIsNaN(x) ? 1 : 0) ^ (MathBlockLegacySinglePrimitives.IsNaN(x) ? 1 : 0));
                    if (diff != 0u)
                        CheckSlow(pattern);
                }

                return;
            }

            var expField = (int)((start >> 23) & 0xffu);
            if (expField == 0 || expField == 0xff)
            {
                for (uint offset = 0; offset < (1u << 20); offset++)
                {
                    var pattern = start | offset;
                    var x = BitConverter.UInt32BitsToSingle(pattern);
                    var diff =
                        (BitConverter.SingleToUInt32Bits(pAbs(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Abs(x))) |
                        (BitConverter.SingleToUInt32Bits(pTrunc(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Truncate(x))) |
                        (BitConverter.SingleToUInt32Bits(pFloor(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Floor(x))) |
                        (BitConverter.SingleToUInt32Bits(pCeil(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Ceiling(x))) |
                        (BitConverter.SingleToUInt32Bits(pRound(x)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Round(x))) |
                        (uint)(pIlogb(x) ^ MathBlockLegacySinglePrimitives.ILogB(x)) |
                        (uint)(pSign(x) ^ MathBlockLegacySinglePrimitives.Sign(x)) |
                        (uint)((pIsFinite(x) ? 1 : 0) ^ (MathBlockLegacySinglePrimitives.IsFinite(x) ? 1 : 0)) |
                        (uint)((pIsNaN(x) ? 1 : 0) ^ (MathBlockLegacySinglePrimitives.IsNaN(x) ? 1 : 0));
                    if (diff != 0u)
                        CheckSlow(pattern);
                }

                return;
            }

            // Normal finite nonzero chunk (expField in 1..254 is constant across all 2^20 patterns): compute the legacy oracle from chunk constants and masks.
            var sign = start & 0x8000_0000u;
            var negative = sign != 0u;
            var legIlogb = expField - 127;
            var legSign = negative ? -1 : 1;
            if (expField < 127)
            {
                var legTrunc = sign;
                var legFloor = negative ? 0xbf80_0000u : 0u;
                var legCeil = negative ? 0x8000_0000u : 0x3f80_0000u;
                var legRoundHigh = sign | 0x3f80_0000u;
                var checkHalf = expField == 126;
                for (uint offset = 0; offset < (1u << 20); offset++)
                {
                    var pattern = start | offset;
                    var mag = pattern & 0x7fff_ffffu;
                    var x = BitConverter.UInt32BitsToSingle(pattern);
                    var legRound = checkHalf && mag > 0x3f00_0000u ? legRoundHigh : legTrunc;
                    var diff =
                        (BitConverter.SingleToUInt32Bits(pAbs(x)) ^ mag) |
                        (BitConverter.SingleToUInt32Bits(pTrunc(x)) ^ legTrunc) |
                        (BitConverter.SingleToUInt32Bits(pFloor(x)) ^ legFloor) |
                        (BitConverter.SingleToUInt32Bits(pCeil(x)) ^ legCeil) |
                        (BitConverter.SingleToUInt32Bits(pRound(x)) ^ legRound) |
                        (uint)(pIlogb(x) ^ legIlogb) |
                        (uint)(pSign(x) ^ legSign) |
                        (pIsFinite(x) ? 0u : 1u) |
                        (pIsNaN(x) ? 1u : 0u);
                    if (diff != 0u)
                        CheckSlow(pattern);
                }
            }
            else if (expField >= 150)
            {
                for (uint offset = 0; offset < (1u << 20); offset++)
                {
                    var pattern = start | offset;
                    var x = BitConverter.UInt32BitsToSingle(pattern);
                    var diff =
                        (BitConverter.SingleToUInt32Bits(pAbs(x)) ^ (pattern & 0x7fff_ffffu)) |
                        (BitConverter.SingleToUInt32Bits(pTrunc(x)) ^ pattern) |
                        (BitConverter.SingleToUInt32Bits(pFloor(x)) ^ pattern) |
                        (BitConverter.SingleToUInt32Bits(pCeil(x)) ^ pattern) |
                        (BitConverter.SingleToUInt32Bits(pRound(x)) ^ pattern) |
                        (uint)(pIlogb(x) ^ legIlogb) |
                        (uint)(pSign(x) ^ legSign) |
                        (pIsFinite(x) ? 0u : 1u) |
                        (pIsNaN(x) ? 1u : 0u);
                    if (diff != 0u)
                        CheckSlow(pattern);
                }
            }
            else
            {
                var unit = 1u << (150 - expField);
                var mask = unit - 1u;
                var half = unit >> 1;
                var forceOdd = expField == 127;
                for (uint offset = 0; offset < (1u << 20); offset++)
                {
                    var pattern = start | offset;
                    var x = BitConverter.UInt32BitsToSingle(pattern);
                    var trunc = pattern & ~mask;
                    var frac = pattern & mask;
                    var legFloor = negative && frac != 0u ? trunc + unit : trunc;
                    var legCeil = !negative && frac != 0u ? trunc + unit : trunc;
                    var odd = forceOdd || (trunc & unit) != 0u;
                    var legRound = frac > half || (frac == half && odd) ? trunc + unit : trunc;
                    var diff =
                        (BitConverter.SingleToUInt32Bits(pAbs(x)) ^ (pattern & 0x7fff_ffffu)) |
                        (BitConverter.SingleToUInt32Bits(pTrunc(x)) ^ trunc) |
                        (BitConverter.SingleToUInt32Bits(pFloor(x)) ^ legFloor) |
                        (BitConverter.SingleToUInt32Bits(pCeil(x)) ^ legCeil) |
                        (BitConverter.SingleToUInt32Bits(pRound(x)) ^ legRound) |
                        (uint)(pIlogb(x) ^ legIlogb) |
                        (uint)(pSign(x) ^ legSign) |
                        (pIsFinite(x) ? 0u : 1u) |
                        (pIsNaN(x) ? 1u : 0u);
                    if (diff != 0u)
                        CheckSlow(pattern);
                }
            }
        });
        Assert.True(bad == 0, $"{bad} differ; {first}");
    }

    private static unsafe void CompareAllBinary(Type library, long count)
    {
        var pCopy = (delegate*<float, float, float>)FunctionPointer(library, "CopySign", typeof(float), typeof(float));
        var pMin = (delegate*<float, float, float>)FunctionPointer(library, "Min", typeof(float), typeof(float));
        var pMax = (delegate*<float, float, float>)FunctionPointer(library, "Max", typeof(float), typeof(float));
        var edges = MathBlockBitsSweeps.SingleEdges;
        long bad = 0;
        var first = string.Empty;

        void CheckSlow(uint a, uint b)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var y = BitConverter.UInt32BitsToSingle(b);
            void CheckPair(string name, float leftValue, float rightValue)
            {
                var left = BitConverter.SingleToUInt32Bits(leftValue);
                var right = BitConverter.SingleToUInt32Bits(rightValue);
                if (left != right && Interlocked.Increment(ref bad) == 1)
                    first = $"{name}({a:x8}, {b:x8}): library {left:x8}, original {right:x8}";
            }
            CheckPair("CopySign", pCopy(x, y), MathBlockLegacySinglePrimitives.CopySign(x, y));
            CheckPair("Min", pMin(x, y), MathBlockLegacySinglePrimitives.Min(x, y));
            CheckPair("Max", pMax(x, y), MathBlockLegacySinglePrimitives.Max(x, y));
        }

        foreach (var a in edges)
        {
            foreach (var b in edges)
                CheckSlow(a, b);
        }

        var pairs = count == 1L << 32 ? 100_000_000L : 2_000_000L;
        _ = Parallel.For(0, (int)((pairs + 65_535) >> 16), chunk =>
        {
            var end = Math.Min(pairs, ((long)chunk + 1) << 16);
            for (var index = (long)chunk << 16; index < end; index++)
            {
                var random = MathBlockBitsSweep.Split((ulong)index + 0x6d2b_79f5ul);
                var a = (uint)random;
                var b = (random >> 62) == 0ul ? (uint)(random >> 20) : edges[(int)((random >> 24) % (ulong)edges.Count)];
                var x = BitConverter.UInt32BitsToSingle(a);
                var y = BitConverter.UInt32BitsToSingle(b);
                var diff =
                    (BitConverter.SingleToUInt32Bits(pCopy(x, y)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.CopySign(x, y))) |
                    (BitConverter.SingleToUInt32Bits(pMin(x, y)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Min(x, y))) |
                    (BitConverter.SingleToUInt32Bits(pMax(x, y)) ^ BitConverter.SingleToUInt32Bits(MathBlockLegacySinglePrimitives.Max(x, y)));
                if (diff != 0u)
                    CheckSlow(a, b);
            }
        });
        Assert.True(bad == 0, $"{bad} differ; {first}");
    }
#pragma warning restore MA0051

    private static unsafe void CompareScale(Type library, Type original, long count)
    {
        var actual = (delegate*<float, int, float>)FunctionPointer(library, "ScaleB", typeof(float), typeof(int));
        var expected = (delegate*<float, int, float>)FunctionPointer(original, "ScaleB", typeof(float), typeof(int));
        long bad = 0;
        var first = string.Empty;
        void Check(uint a, int n)
        {
            var x = BitConverter.UInt32BitsToSingle(a);
            var left = BitConverter.SingleToUInt32Bits(actual(x, n));
            var right = BitConverter.SingleToUInt32Bits(expected(x, n));
            if (left != right && Interlocked.Increment(ref bad) == 1)
                first = $"ScaleB({a:x8}, {n}): library {left:x8}, original {right:x8}";
        }

        foreach (var a in MathBlockBitsSweeps.SingleEdges)
        {
            for (var n = -400; n <= 400; n++)
                Check(a, n);
            Check(a, int.MinValue);
            Check(a, int.MaxValue);
        }

        var total = count == 1L << 32 ? 100_000_000L : 2_000_000L;
        _ = Parallel.For(0, (int)((total + 65_535) >> 16), chunk =>
        {
            var end = Math.Min(total, ((long)chunk + 1) << 16);
            for (var index = (long)chunk << 16; index < end; index++)
            {
                var random = MathBlockBitsSweep.Split((ulong)index + 0x3c6e_f372ul);
                var a = (uint)random;
                var n = (int)((random >> 40) % 701ul) - 350;
                var x = BitConverter.UInt32BitsToSingle(a);
                var left = BitConverter.SingleToUInt32Bits(actual(x, n));
                var right = BitConverter.SingleToUInt32Bits(expected(x, n));
                if (left != right && Interlocked.Increment(ref bad) == 1)
                    first = $"ScaleB({a:x8}, {n}): library {left:x8}, original {right:x8}";
            }
        });
        Assert.True(bad == 0, $"{bad} differ; {first}");
    }
}
