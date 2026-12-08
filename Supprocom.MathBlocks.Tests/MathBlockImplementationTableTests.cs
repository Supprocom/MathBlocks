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
        var original = typeof(MathBlockLegacySinglePrimitives);
        foreach (var name in new[] { "Abs", "Truncate", "Floor", "Ceiling", "Round" })
            CompareUnary<float>(primitives, original, name, count, BitConverter.SingleToUInt32Bits);
        foreach (var name in new[] { "ILogB", "Sign" })
            CompareUnary<int>(primitives, original, name, count, value => (uint)value);
        foreach (var name in new[] { "IsFinite", "IsNaN" })
            CompareUnary<bool>(primitives, original, name, count, value => value ? 1u : 0u);
        foreach (var name in new[] { "CopySign", "Min", "Max" })
            CompareBinary(primitives, original, name, count);
        CompareScale(primitives, original, count);
    }

    private static MethodInfo Method(Type type, string name, params Type[] parameters) =>
        type.GetMethod(name, BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic, parameters)!;

    private static void CompareUnary<TResult>(Type library, Type original, string name, long count, Func<TResult, uint> encode)
    {
        var actual = Method(library, name, typeof(float)).CreateDelegate<Func<float, TResult>>();
        var expected = Method(original, name, typeof(float)).CreateDelegate<Func<float, TResult>>();
        var bad = 0L;
        var first = string.Empty;
        void Check(uint pattern)
        {
            var x = BitConverter.UInt32BitsToSingle(pattern);
            var left = encode(actual(x));
            var right = encode(expected(x));
            if (left != right && Interlocked.Increment(ref bad) == 1)
                first = $"{name}({pattern:x8}): library {left:x8}, original {right:x8}";
        }

        foreach (var edge in MathBlockBitsSweeps.SingleEdges)
            Check(edge);
        _ = Parallel.For(0, (int)(count >> 16), chunk =>
        {
            for (var offset = 0L; offset < 65_536; offset++)
            {
                var index = ((long)chunk << 16) | (uint)offset;
                Check(count == 1L << 32 ? (uint)index : (uint)((ulong)index * 0x9e37_79b1ul));
            }
        });
        Assert.True(bad == 0, $"{bad} differ; {first}");
    }

    private static void CompareBinary(Type library, Type original, string name, long count)
    {
        var actual = Method(library, name, typeof(float), typeof(float)).CreateDelegate<Func<float, float, float>>();
        var expected = Method(original, name, typeof(float), typeof(float)).CreateDelegate<Func<float, float, float>>();
        var edges = MathBlockBitsSweeps.SingleEdges;
        long bad = 0;
        string first = string.Empty;
        void Check(uint a, uint b)
        {
            var left = BitConverter.SingleToUInt32Bits(actual(BitConverter.UInt32BitsToSingle(a), BitConverter.UInt32BitsToSingle(b)));
            var right = BitConverter.SingleToUInt32Bits(expected(BitConverter.UInt32BitsToSingle(a), BitConverter.UInt32BitsToSingle(b)));
            if (left != right && Interlocked.Increment(ref bad) == 1)
                first = $"{name}({a:x8}, {b:x8}): library {left:x8}, original {right:x8}";
        }

        foreach (var a in edges)
        {
            foreach (var b in edges)
                Check(a, b);
        }

        var pairs = count == 1L << 32 ? 100_000_000L : 2_000_000L;
        _ = Parallel.For(0, (int)((pairs + 65_535) >> 16), chunk =>
        {
            var end = Math.Min(pairs, ((long)chunk + 1) << 16);
            for (var index = (long)chunk << 16; index < end; index++)
            {
                var random = MathBlockBitsSweep.Split((ulong)index + 0x6d2b_79f5ul);
                Check((uint)random, (random >> 62) == 0ul ? (uint)(random >> 20) : edges[(int)((random >> 24) % (ulong)edges.Count)]);
            }
        });
        Assert.True(bad == 0, $"{bad} differ; {first}");
    }

    private static void CompareScale(Type library, Type original, long count)
    {
        var actual = Method(library, "ScaleB", typeof(float), typeof(int)).CreateDelegate<Func<float, int, float>>();
        var expected = Method(original, "ScaleB", typeof(float), typeof(int)).CreateDelegate<Func<float, int, float>>();
        long bad = 0;
        string first = string.Empty;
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
                Check((uint)random, (int)((random >> 40) % 701ul) - 350);
            }
        });
        Assert.True(bad == 0, $"{bad} differ; {first}");
    }
}
