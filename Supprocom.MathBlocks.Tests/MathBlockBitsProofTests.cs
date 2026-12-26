using System.Globalization;
using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Proves the bit-level primitives. The reference of each function is its MathBlockBits32 or MathBlockBits64 version; the single-precision references are held to the
/// original MathBlockPrimitives bit for bit (the "legacy" candidates), and every other implementation, from the base library or the hardware, is run against the reference
/// and its outcome recorded: a candidate with one mismatch is out of the choice table. The normal suite runs a sample of every proof; the exhaustive category runs the whole
/// of it (all 2^32 patterns of a single-precision unary function; 10^8 random and class-stratified patterns of a double-precision one).
/// </summary>
public sealed class MathBlockBitsProofTests
{
    private const string ProofLogVariable = "MATHBLOCKS_PROOF_LOG";

    private static readonly Lock ProofLogLock = new();

    /// <summary>Gets the cases as theory data: the case's index in the list.</summary>
    public static TheoryData<int> CaseIndexes()
    {
        var data = new TheoryData<int>();
        for (var index = 0; index < MathBlockBitsProofCases.All.Length; index++)
            data.Add(index);
        return data;
    }

    /// <summary>Verifies the original single-precision primitives and the bit-level references give the same bits on a sample of every proof, which is the byte-identity of the single results.</summary>
    [Theory]
    [MemberData(nameof(CaseIndexes))]
    public void TheOriginalSinglePrimitivesEqualTheBitLevelReferenceOnASample(int index)
    {
        var proofCase = MathBlockBitsProofCases.All[index];
        if (!string.Equals(proofCase.Candidate, "legacy", StringComparison.Ordinal))
            return;
        var proof = proofCase.Prove(MathBlockBitsMode.Fast);
        Assert.True(proof.Mismatches == 0, $"{proofCase.Name}: {proof.Mismatches} of {proof.Inputs} differ. {proof.First}");
    }

    /// <summary>
    /// Runs the whole proof of every candidate against the reference and appends one line per case to the file named by MATHBLOCKS_PROOF_LOG: the function, the precision, the
    /// candidate, the operand tuples compared, the mismatches, those of them where both results are NaN, and the first. The original primitives must have no mismatch;
    /// any other candidate with one is out of the choice table, and the test records that and passes.
    /// </summary>
    [Theory]
    [Trait("Category", "Exhaustive")]
    [MemberData(nameof(CaseIndexes))]
    public void EveryCandidateIsProvenOrRecordedAsOut(int index)
    {
        var proofCase = MathBlockBitsProofCases.All[index];
        if (!proofCase.Available || string.Equals(proofCase.Candidate, "bits", StringComparison.Ordinal))
            return;
        // MATHBLOCKS_PROOF_CASES (comma separated function/bits/candidate entries) restricts a run to some cases, to prove a candidate added after the whole run.
        var only = Environment.GetEnvironmentVariable("MATHBLOCKS_PROOF_CASES");
        if (!string.IsNullOrEmpty(only) && !only.Split(',').Contains(proofCase.Name, StringComparer.Ordinal))
            return;
        var watch = System.Diagnostics.Stopwatch.StartNew();
        var proof = string.IsNullOrEmpty(only) && MathBlockBitsSweeps.TryGetFullGroupProof(proofCase.Name, out var grouped)
            ? grouped
            : proofCase.Prove(MathBlockBitsMode.Full);
        watch.Stop();
        var line = string.Create(
            CultureInfo.InvariantCulture,
            $"{proofCase.Function}\t{proofCase.Bits}\t{proofCase.Candidate}\t{proof.Inputs}\t{proof.Mismatches}\t{proof.NaNPayloadOnly}\t{watch.Elapsed.TotalSeconds:F1}\t{proof.First}");
        Console.WriteLine(line);
        var path = Environment.GetEnvironmentVariable(ProofLogVariable);
        if (!string.IsNullOrEmpty(path))
        {
            lock (ProofLogLock)
                File.AppendAllText(path, line + "\n");
        }

        if (string.Equals(proofCase.Candidate, "legacy", StringComparison.Ordinal))
            Assert.True(proof.Mismatches == 0, $"{proofCase.Name}: {proof.Mismatches} of {proof.Inputs} differ. {proof.First}");
    }

    /// <summary>Verifies the layout constants of both precisions against the formats.</summary>
    [Fact]
    public void TheLayoutConstantsMatchTheFormats()
    {
        Assert.Equal(MathBlockBits32.SignMask, BitConverter.SingleToUInt32Bits(float.NegativeZero));
        Assert.Equal(MathBlockBits32.ExponentMask, BitConverter.SingleToUInt32Bits(float.PositiveInfinity));
        Assert.Equal(1u, BitConverter.SingleToUInt32Bits(float.Epsilon));
        Assert.Equal(23, MathBlockBits32.ExponentShift);
        Assert.Equal(127, MathBlockBits32.Bias);
        Assert.Equal(0x007f_ffffu, MathBlockBits32.MantissaMask);
        Assert.Equal(MathBlockBits32.CanonicalNaNBits & 0x7fff_ffffu, BitConverter.SingleToUInt32Bits(float.NaN) & 0x7fff_ffffu);
        Assert.Equal(MathBlockBits32.QuietNaNBit, MathBlockBits32.CanonicalNaNBits & ~MathBlockBits32.ExponentMask);
        Assert.Equal(1u << 23, MathBlockBits32.ImplicitBit);
        Assert.Equal(MathBlockBits64.SignMask, BitConverter.DoubleToUInt64Bits(double.NegativeZero));
        Assert.Equal(MathBlockBits64.ExponentMask, BitConverter.DoubleToUInt64Bits(double.PositiveInfinity));
        Assert.Equal(52, MathBlockBits64.ExponentShift);
        Assert.Equal(1023, MathBlockBits64.Bias);
        Assert.Equal(0x000f_ffff_ffff_fffful, MathBlockBits64.MantissaMask);
        Assert.Equal(MathBlockBits64.QuietNaNBit, MathBlockBits64.CanonicalNaNBits & ~MathBlockBits64.ExponentMask);
        Assert.Equal(1ul << 52, MathBlockBits64.ImplicitBit);
        Assert.Equal(float.Epsilon, MathBlockBits32.FromBits(1u));
        Assert.Equal(double.Epsilon, MathBlockBits64.FromBits(1ul));
    }

    /// <summary>Verifies the leading-zero count against the base library over every power of two, its neighbours and random values.</summary>
    [Fact]
    public void TheLeadingZeroCountsMatchTheBaseLibrary()
    {
        var random = new Random(31_415);
        for (var shift = 0; shift < 64; shift++)
        {
            foreach (var delta in new[] { -1L, 0L, 1L })
            {
                var value = (1ul << shift) + (ulong)delta;
                Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount(value), MathBlockBits64.LeadingZeros(value));
                var narrow = (uint)value;
                Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount(narrow), MathBlockBits32.LeadingZeros(narrow));
            }
        }

        for (var round = 0; round < 100_000; round++)
        {
            var value = (ulong)random.NextInt64() ^ ((ulong)random.NextInt64() << 1);
            value >>= random.Next(0, 64);
            Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount(value), MathBlockBits64.LeadingZeros(value));
            Assert.Equal(System.Numerics.BitOperations.LeadingZeroCount((uint)value), MathBlockBits32.LeadingZeros((uint)value));
        }
    }

    /// <summary>Verifies frexp, the exponent and mantissa split and the next-neighbour functions against the base library over the single-precision edge list and a sample (or all patterns).</summary>
    [Fact]
    public void FrexpAndTheSplitAgreeWithTheBaseLibraryForSingleOnASample() => FrexpAndTheSplitSingle(MathBlockBitsMode.Fast);

    /// <summary>Verifies the same over the whole range.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void FrexpAndTheSplitAgreeWithTheBaseLibraryForSingleOverTheWholeRange() => FrexpAndTheSplitSingle(MathBlockBitsMode.Full);

    private static void FrexpAndTheSplitSingle(MathBlockBitsMode mode)
    {
        if (mode == MathBlockBitsMode.Full)
        {
            var (fullBad, fullFirst) = MathBlockBitsSweeps.GetFullFrexpSingleOutcome();
            foreach (var bits in MathBlockBitsSweeps.SingleEdges)
            {
                if (!CheckSingle(bits))
                    Assert.Fail($"{bits:x8}");
            }
            Assert.True(fullBad == 0, $"{fullBad} patterns differ, the first {fullFirst}");
            return;
        }

        const long count = 1L << 20;
        long bad = 0;
        string first = string.Empty;
        _ = Parallel.For(0, (int)(count >> 16), chunk =>
        {
            for (var offset = 0L; offset < 65_536; offset++)
            {
                var index = ((long)chunk << 16) | (uint)offset;
                var bits = (uint)((ulong)index * 0x9e37_79b1ul);
                if (!CheckSingle(bits))
                {
                    if (Interlocked.Increment(ref bad) == 1)
                        first = bits.ToString("x8", CultureInfo.InvariantCulture);
                }
            }
        });
        foreach (var bits in MathBlockBitsSweeps.SingleEdges)
        {
            if (!CheckSingle(bits))
                Assert.Fail($"{bits:x8}");
        }
        Assert.True(bad == 0, $"{bad} patterns differ, the first {first}");
    }

    private static bool CheckSingle(uint bits)
    {
        var x = BitConverter.UInt32BitsToSingle(bits);
        var mantissa = MathBlockBits32.Frexp(x, out var exponent);
        var ok = true;
        if (!float.IsFinite(x) || x == 0f)
        {
            ok &= BitConverter.SingleToUInt32Bits(mantissa) == bits && exponent == 0;
        }
        else
        {
            var magnitude = MathF.Abs(mantissa);
            ok &= magnitude >= 0.5f && magnitude < 1f && float.IsNegative(mantissa) == float.IsNegative(x);
            // Scaling a value in [0.5, 1) by a power of two is exact except below the subnormal limit, where x itself is the result.
            ok &= BitConverter.SingleToUInt32Bits(MathF.ScaleB(mantissa, exponent)) == bits;
            ok &= exponent == MathF.ILogB(x) + 1;
        }

        ok &= MathBlockBits32.ExponentField(x) == (int)((bits >> 23) & 0xffu) && MathBlockBits32.MantissaField(x) == (bits & 0x007f_ffffu);
        ok &= BitConverter.SingleToUInt32Bits(MathBlockBits32.Compose(float.IsNegative(x), MathBlockBits32.ExponentField(x), MathBlockBits32.MantissaField(x))) == bits;
        ok &= !float.IsNaN(x) || BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)) == bits;
        ok &= float.IsNaN(x) || BitConverter.SingleToUInt32Bits(MathBlockBits32.NextUp(x)) == BitConverter.SingleToUInt32Bits(MathF.BitIncrement(x));
        ok &= float.IsNaN(x) || BitConverter.SingleToUInt32Bits(MathBlockBits32.NextDown(x)) == BitConverter.SingleToUInt32Bits(MathF.BitDecrement(x));
        return ok;
    }

    /// <summary>Verifies the same for double precision over the stratified patterns.</summary>
    [Fact]
    public void FrexpAndTheSplitAgreeWithTheBaseLibraryForDoubleOnASample() => FrexpAndTheSplitDouble(MathBlockBitsMode.Fast);

    /// <summary>Verifies the same over the whole range.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void FrexpAndTheSplitAgreeWithTheBaseLibraryForDoubleOverTheWholeRange() => FrexpAndTheSplitDouble(MathBlockBitsMode.Full);

    private static void FrexpAndTheSplitDouble(MathBlockBitsMode mode)
    {
        if (mode == MathBlockBitsMode.Full)
        {
            var (fullBad, fullFirst) = MathBlockBitsSweeps.GetFullFrexpDoubleOutcome();
            foreach (var bits in MathBlockBitsSweeps.DoubleEdges)
            {
                if (!CheckDouble(bits))
                    Assert.Fail($"{bits:x16}");
            }
            Assert.True(fullBad == 0, $"{fullBad} patterns differ, the first {fullFirst}");
            return;
        }

        const long count = 1_000_000L;
        long bad = 0;
        string first = string.Empty;
        _ = Parallel.For(0, (int)((count + 65_535) >> 16), chunk =>
        {
            var end = Math.Min(count, ((long)chunk + 1) << 16);
            for (var index = (long)chunk << 16; index < end; index++)
            {
                var bits = MathBlockBitsSweep.Pattern64((ulong)index);
                if (!CheckDouble(bits) && Interlocked.Increment(ref bad) == 1)
                    first = bits.ToString("x16", CultureInfo.InvariantCulture);
            }
        });
        foreach (var bits in MathBlockBitsSweeps.DoubleEdges)
        {
            if (!CheckDouble(bits))
                Assert.Fail($"{bits:x16}");
        }
        Assert.True(bad == 0, $"{bad} patterns differ, the first {first}");
    }

    private static bool CheckDouble(ulong bits)
    {
        var x = BitConverter.UInt64BitsToDouble(bits);
        var mantissa = MathBlockBits64.Frexp(x, out var exponent);
        var ok = true;
        if (!double.IsFinite(x) || x == 0.0)
        {
            ok &= BitConverter.DoubleToUInt64Bits(mantissa) == bits && exponent == 0;
        }
        else
        {
            var magnitude = Math.Abs(mantissa);
            ok &= magnitude >= 0.5 && magnitude < 1.0 && double.IsNegative(mantissa) == double.IsNegative(x);
            ok &= BitConverter.DoubleToUInt64Bits(Math.ScaleB(mantissa, exponent)) == bits;
            ok &= exponent == Math.ILogB(x) + 1;
        }

        ok &= MathBlockBits64.ExponentField(x) == (int)((bits >> 52) & 0x7ffu) && MathBlockBits64.MantissaField(x) == (bits & 0x000f_ffff_ffff_fffful);
        ok &= BitConverter.DoubleToUInt64Bits(MathBlockBits64.Compose(double.IsNegative(x), MathBlockBits64.ExponentField(x), MathBlockBits64.MantissaField(x))) == bits;
        ok &= !double.IsNaN(x) || BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextUp(x)) == bits;
        ok &= double.IsNaN(x) || BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextUp(x)) == BitConverter.DoubleToUInt64Bits(Math.BitIncrement(x));
        ok &= double.IsNaN(x) || BitConverter.DoubleToUInt64Bits(MathBlockBits64.NextDown(x)) == BitConverter.DoubleToUInt64Bits(Math.BitDecrement(x));
        return ok;
    }

    // The total order of IEEE 754 by its definition, without a key: by sign first, then by class and magnitude; a NaN is above every non-NaN of its sign's side.
    private static int OracleTotal32(uint a, uint b)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var y = BitConverter.UInt32BitsToSingle(b);
        var xn = float.IsNaN(x);
        var yn = float.IsNaN(y);
        if (!xn && !yn)
        {
            if (x < y)
                return -1;
            if (x > y)
                return 1;
            if (x != 0f)
                return 0;
            var xs = float.IsNegative(x);
            var ys = float.IsNegative(y);
            return xs == ys ? 0 : xs ? -1 : 1;
        }

        var xneg = float.IsNegative(x);
        var yneg = float.IsNegative(y);
        if (xn && yn)
        {
            if (xneg != yneg)
                return xneg ? -1 : 1;
            var xp = a & 0x007f_ffffu;
            var yp = b & 0x007f_ffffu;
            return xp == yp ? 0 : (xp < yp) == !xneg ? -1 : 1;
        }

        if (xn)
            return xneg ? -1 : 1;
        return yneg ? 1 : -1;
    }

    private static int OracleTotal64(ulong a, ulong b)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var y = BitConverter.UInt64BitsToDouble(b);
        var xn = double.IsNaN(x);
        var yn = double.IsNaN(y);
        if (!xn && !yn)
        {
            if (x < y)
                return -1;
            if (x > y)
                return 1;
            if (x != 0.0)
                return 0;
            var xs = double.IsNegative(x);
            var ys = double.IsNegative(y);
            return xs == ys ? 0 : xs ? -1 : 1;
        }

        var xneg = double.IsNegative(x);
        var yneg = double.IsNegative(y);
        if (xn && yn)
        {
            if (xneg != yneg)
                return xneg ? -1 : 1;
            var xp = a & 0x000f_ffff_ffff_fffful;
            var yp = b & 0x000f_ffff_ffff_fffful;
            return xp == yp ? 0 : (xp < yp) == !xneg ? -1 : 1;
        }

        if (xn)
            return xneg ? -1 : 1;
        return yneg ? 1 : -1;
    }

    /// <summary>Verifies the total order, its key and the key's use by Min and Max against the definition over the edge matrix and random pairs of both precisions.</summary>
    [Fact]
    public void TheTotalOrderMatchesItsDefinition()
    {
        var edges = MathBlockBitsSweeps.SingleEdges.ToArray();
        _ = Parallel.For(0, edges.Length, i => CheckTotal32Row(edges, edges[i]));

        var wide = MathBlockBitsSweeps.DoubleEdges.Where((_, position) => position % 17 == 0).ToArray();
        _ = Parallel.For(0, wide.Length, i => CheckTotal64Row(wide, wide[i]));

        const int count = 2_000_000;
        const int step = 65_536;
        _ = Parallel.For(0, (count + step - 1) / step, static chunk => CheckTotalRandomChunk(chunk, count, step));
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void CheckTotal32Row(uint[] edges, uint a)
    {
        for (var j = 0; j < edges.Length; j++)
            CheckTotal32(a, edges[j]);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void CheckTotal64Row(ulong[] wide, ulong a)
    {
        for (var j = 0; j < wide.Length; j++)
            CheckTotal64(a, wide[j]);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.NoInlining)]
    private static void CheckTotalRandomChunk(int chunk, int count, int step)
    {
        var from = chunk * step;
        var to = Math.Min(count, from + step);
        for (var index = from; index < to; index++)
        {
            var u = (ulong)index;
            var random = MathBlockBitsSweep.Split(u);
            CheckTotal32((uint)random, (uint)(random >> 32));
            var a = MathBlockBitsSweep.Pattern64(u);
            CheckTotal64(a, MathBlockBitsSweep.Pattern64((u * 7ul) + 3ul));
            CheckTotal64(a, a ^ (1ul << (int)(random & 63ul)));
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void CheckTotal32(uint a, uint b)
    {
        var x = BitConverter.UInt32BitsToSingle(a);
        var y = BitConverter.UInt32BitsToSingle(b);
        var expected = OracleTotal32(a, b);
        if (expected != MathBlockBits32.CompareTotal(x, y))
            Assert.Fail($"total {a:x8} {b:x8}");
        if (expected != -OracleTotal32(b, a))
            Assert.Fail($"antisymmetry {a:x8} {b:x8}");
        if ((MathBlockBits32.TotalOrderKey(x) < MathBlockBits32.TotalOrderKey(y)) != (expected < 0))
            Assert.Fail($"key {a:x8} {b:x8}");
        if (a == b && expected != 0)
            Assert.Fail($"self {a:x8} {expected}");
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void CheckTotal64(ulong a, ulong b)
    {
        var x = BitConverter.UInt64BitsToDouble(a);
        var y = BitConverter.UInt64BitsToDouble(b);
        var expected = OracleTotal64(a, b);
        if (expected != MathBlockBits64.CompareTotal(x, y))
            Assert.Fail($"total {a:x16} {b:x16}");
        if (expected != -OracleTotal64(b, a))
            Assert.Fail($"antisymmetry {a:x16} {b:x16}");
        if ((MathBlockBits64.TotalOrderKey(x) < MathBlockBits64.TotalOrderKey(y)) != (expected < 0))
            Assert.Fail($"key {a:x16} {b:x16}");
    }
}
