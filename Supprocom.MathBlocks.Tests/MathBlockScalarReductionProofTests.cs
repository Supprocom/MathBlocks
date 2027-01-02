using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Proves the bit-level argument reduction and reconstruction of the single-precision exponential, natural logarithm and power bit for bit against the frozen implementation
/// (<see cref="MathBlockFrozenScalarReductions"/>), NaN payloads included.
/// </summary>
public sealed class MathBlockScalarReductionProofTests(ITestOutputHelper output)
{
    private const int Lanes = 16;
    private const int ChunksPerLane = 16;
    private const uint ChunkSize = 1u << 24;
    private const int RandomPairs = 100_000_000;
    private const int PairChunk = 1_000_000;

    private static readonly Func<float, float> Exponential = UnaryKernel("scalar.exponential");
    private static readonly Func<float, float> NaturalLogarithm = UnaryKernel("scalar.natural-logarithm");
    private static readonly Func<float, float, float> Power = BinaryKernel("scalar.power");

    private static Func<float, float> UnaryKernel(string identifier) =>
        (Func<float, float>)typeof(MathBlockOperation)
            .GetProperty("UnaryKernel", BindingFlags.Instance | BindingFlags.NonPublic)!
            .GetValue(MathBlockCatalog.Standard.Get(identifier))!;

    private static Func<float, float, float> BinaryKernel(string identifier) =>
        (Func<float, float, float>)typeof(MathBlockOperation)
            .GetProperty("BinaryKernel", BindingFlags.Instance | BindingFlags.NonPublic)!
            .GetValue(MathBlockCatalog.Standard.Get(identifier))!;

    // A large odd step over the single patterns: it meets every exponent of both signs with many mantissas.
    private const uint ShortStep = 4_099;

    // Zeros, ones, the subnormal and normal limits, infinities and quiet and signalling NaNs, with both signs.
    private static readonly uint[] SpecialPatterns =
    [
        0x0000_0000u, 0x8000_0000u, 0x0000_0001u, 0x8000_0001u, 0x007f_ffffu, 0x807f_ffffu, 0x0080_0000u, 0x8080_0000u,
        0x3f80_0000u, 0xbf80_0000u, 0x7f7f_ffffu, 0xff7f_ffffu, 0x7f80_0000u, 0xff80_0000u, 0x7fc0_0000u, 0xffc0_0000u,
        0x7fa0_0000u, 0xffa0_0000u, 0x7f80_0001u, 0xff80_0001u
    ];

    /// <summary>The lane numbers of the exhaustive exponential and logarithm theories.</summary>
    public static TheoryData<int> LaneNumbers
    {
        get
        {
            var lanes = new TheoryData<int>();
            for (var lane = 0; lane < Lanes; lane++)
                lanes.Add(lane);
            return lanes;
        }
    }

    /// <summary>Compares the exponential with the frozen one over one sixteenth of the 2^32 single bit patterns.</summary>
    [Theory]
    [Trait("Category", "Exhaustive")]
    [MemberData(nameof(LaneNumbers))]
    public void ExponentialMatchesTheFrozenImplementationOverEveryBitPattern(int lane) =>
        ProveLane("exponential", lane, exponential: true);

    /// <summary>Compares the natural logarithm with the frozen one over one sixteenth of the 2^32 single bit patterns.</summary>
    [Theory]
    [Trait("Category", "Exhaustive")]
    [MemberData(nameof(LaneNumbers))]
    public void NaturalLogarithmMatchesTheFrozenImplementationOverEveryBitPattern(int lane) =>
        ProveLane("natural logarithm", lane, exponential: false);

    /// <summary>Compares the exponential with the frozen one over the special values and a sample of the single bit patterns.</summary>
    [Fact]
    public void ExponentialMatchesTheFrozenImplementationOverASampleOfThePatterns()
    {
        var mismatches = 0L;
        var firsts = new string[1];
        CheckExpChunkScalar(0u, 0, ref mismatches, firsts, ShortStep, 1UL << 32);
        foreach (var bits in SpecialPatterns)
            CheckExpChunkScalar(bits, 0, ref mismatches, firsts, length: 1);
        Assert.True(mismatches == 0L, $"{mismatches} mismatches; first {firsts[0]}");
    }

    /// <summary>Compares the natural logarithm with the frozen one over the special values and a sample of the single bit patterns.</summary>
    [Fact]
    public void NaturalLogarithmMatchesTheFrozenImplementationOverASampleOfThePatterns()
    {
        var mismatches = 0L;
        var firsts = new string[1];
        CheckLogChunkScalar(0u, 0, ref mismatches, firsts, ShortStep, 1UL << 32);
        foreach (var bits in SpecialPatterns)
            CheckLogChunkScalar(bits, 0, ref mismatches, firsts, length: 1);
        Assert.True(mismatches == 0L, $"{mismatches} mismatches; first {firsts[0]}");
    }

    /// <summary>Compares the power with the frozen one over the class matrix of operands.</summary>
    [Fact]
    public void PowerMatchesTheFrozenImplementationOverTheClassMatrix()
    {
        var classes = PowerClasses();
        var slice = ExhaustiveSlice.FromEnvironment();
        var (firstRow, endRow) = slice.Chunks(classes.Length);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{slice}: power class matrix rows {firstRow}..{endRow - 1} of {classes.Length}"));
        var mismatches = 0;
        var first = string.Empty;
        for (var row = firstRow; row < endRow; row++)
        {
            var value = classes[row];
            foreach (var exponent in classes)
            {
                var expected = MathBlockFrozenScalarReductions.Power(value, exponent);
                var actual = Power(value, exponent);
                if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                    continue;
                if (mismatches++ == 0)
                    first = Describe(value, exponent, expected, actual);
            }
        }

        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"power class matrix: {endRow - firstRow}x{classes.Length} pairs, {mismatches} mismatches"));
        Assert.True(mismatches == 0, $"{mismatches} mismatches; first {first}");
    }

    /// <summary>Compares the power with the frozen one over 10^8 pairs of a fixed seed: random bit patterns, random magnitudes, and arguments that make the exponential and logarithm paths busy.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void PowerMatchesTheFrozenImplementationOverOneHundredMillionRandomPairs()
    {
        var chunks = RandomPairs / PairChunk;
        var slice = ExhaustiveSlice.FromEnvironment();
        var (firstChunk, endChunk) = slice.Chunks(chunks);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{slice}: power random chunks {firstChunk}..{endChunk - 1} of {chunks}, pairs {(long)firstChunk * PairChunk}..{((long)endChunk * PairChunk) - 1}"));
        var firsts = new string[chunks];
        var mismatches = PowerRandomMismatches(firstChunk, endChunk, firsts);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"power random: {(long)(endChunk - firstChunk) * PairChunk} pairs, {mismatches} mismatches"));
        Assert.True(mismatches == 0L, $"{mismatches} mismatches; first {Array.Find(firsts, text => text is not null)}");
    }

    /// <summary>Compares the power with the frozen one over the first 10^6 of the random pairs.</summary>
    [Fact]
    public void PowerMatchesTheFrozenImplementationOverOneMillionRandomPairs()
    {
        var firsts = new string[1];
        var mismatches = PowerRandomMismatches(0, 1, firsts);
        Assert.True(mismatches == 0L, $"{mismatches} mismatches; first {firsts[0]}");
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static long PowerRandomMismatches(int firstChunk, int endChunk, string[] firsts)
    {
        var mismatches = 0L;
        _ = Parallel.For(firstChunk, endChunk, chunk =>
        {
            var random = new Random(20_261_202 + chunk);
            var localMismatches = 0L;
            string? localFirst = null;
            for (var index = 0; index < PairChunk; index++)
            {
                var value = DrawOperand(random, index & 3);
                var exponent = DrawOperand(random, (index >> 2) & 3);
                var expected = MathBlockFrozenScalarReductions.Power(value, exponent);
                var actual = Power(value, exponent);
                if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                    continue;
                localMismatches++;
                localFirst ??= Describe(value, exponent, expected, actual);
            }

            if (localMismatches != 0L)
            {
                _ = Interlocked.Add(ref mismatches, localMismatches);
                firsts[chunk] ??= localFirst!;
            }
        });
        return mismatches;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static float DrawOperand(Random random, int kind)
    {
        switch (kind)
        {
            case 0:
                return MathBlockBits32.FromBits((uint)random.NextInt64(0, 1L << 32));
            case 1:
                return (float)((random.NextDouble() * 2_000.0) - 1_000.0);
            case 2:
                return (float)random.NextDouble() * 10f;
            default:
                var value = (random.NextDouble() * 40.0) - 20.0;
                return random.Next(0, 3) switch
                {
                    0 => (float)Math.Round(value, MidpointRounding.ToEven),
                    1 => (float)(Math.Round(value * 10.0, MidpointRounding.ToEven) / 10.0),
                    _ => (float)(Math.Round(value * 100.0, MidpointRounding.ToEven) / 100.0),
                };
        }
    }

    private static float[] PowerClasses()
    {
        var edges = new List<float>
        {
            0f, -0f, 1f, -1f, 2f, -2f, 0.5f, -0.5f, 3f, 10f, -10f, 100f, 0.1f, 1.5f, 88f, -88f, 104f, -104f, 1e10f, -1e10f, 1e20f, -1e20f, 1e30f, 1e38f, -1e38f,
            9.2233720368547758e18f, -9.2233720368547758e18f, 1.1754944e-38f, 1e-40f, float.Epsilon, -float.Epsilon, float.MaxValue, float.MinValue,
            float.PositiveInfinity, float.NegativeInfinity, float.NaN, -float.NaN,
            MathBlockBits32.FromBits(0x7fa0_0000u), MathBlockBits32.FromBits(0xffc1_2345u), 16777216f, 16777217f, 8388608.5f, 2.718281828f, 0.693147f, 1e-10f, 1e-5f,
        };
        var random = new Random(20_261_203);
        for (var index = 0; index < 60; index++)
            edges.Add(DrawOperand(random, index & 3));
        return [.. edges];
    }

    private static string Describe(float value, float exponent, float expected, float actual) => string.Create(
        CultureInfo.InvariantCulture,
        $"({value:R} [{MathBlockBits32.ToBits(value):x8}], {exponent:R} [{MathBlockBits32.ToBits(exponent):x8}]): frozen {MathBlockBits32.ToBits(expected):x8}, new {MathBlockBits32.ToBits(actual):x8}");

    // Exact IEEE-754 AVX2 evaluation of the frozen exponential for normal finite chunks strictly inside (-32, 32).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<uint> FrozenExpNormalAvx2(Vector256<float> value)
    {
        var expVal = Avx.Floor(Avx.Add(Avx.Multiply(Vector256.Create(1.44269504088896340736f), value), Vector256.Create(0.5f)));
        var expInt = Avx.ConvertToVector256Int32WithTruncation(expVal);
        var reduced = Avx.Subtract(value, Avx.Multiply(expVal, Vector256.Create(0.693359375f)));
        reduced = Avx.Subtract(reduced, Avx.Multiply(expVal, Vector256.Create(-0.000212194440054690582768f)));
        var square = Avx.Multiply(reduced, reduced);
        var numPoly = Avx.Add(Avx.Multiply(Vector256.Create(0.000126177193074810590878f), square), Vector256.Create(0.03029944077074419613f));
        var numerator = Avx.Multiply(reduced, Avx.Add(Avx.Multiply(numPoly, square), Vector256.Create(1f)));
        var denPoly = Avx.Add(Avx.Multiply(Vector256.Create(0.00000300198505138664455042f), square), Vector256.Create(0.00252448340349684104192f));
        denPoly = Avx.Add(Avx.Multiply(denPoly, square), Vector256.Create(0.227265548208155028766f));
        var denominator = Avx.Add(Avx.Multiply(denPoly, square), Vector256.Create(2f));
        var mant = Avx.Add(Vector256.Create(1f), Avx.Divide(Avx.Multiply(Vector256.Create(2f), numerator), Avx.Subtract(denominator, numerator)));
        return Avx2.Add(mant.AsInt32(), Avx2.ShiftLeftLogical(expInt, 23)).AsUInt32();
    }

    // Shared rational core of the frozen natural logarithm for a reduced argument in [sqrt(1/2) - 1, sqrt(2) - 1).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> FrozenLogPolyAvx2(Vector256<float> reduced, out Vector256<float> halfSquare)
    {
        var square = Avx.Multiply(reduced, reduced);
        var num = Avx.Add(Avx.Multiply(Vector256.Create(0.000101875663804580931796f), reduced), Vector256.Create(0.497494994976747001425f));
        num = Avx.Add(Avx.Multiply(num, reduced), Vector256.Create(4.70579119878881725854f));
        num = Avx.Add(Avx.Multiply(num, reduced), Vector256.Create(14.4989225341610930846f));
        num = Avx.Add(Avx.Multiply(num, reduced), Vector256.Create(17.9368678507819816313f));
        num = Avx.Add(Avx.Multiply(num, reduced), Vector256.Create(7.70838733755885391666f));
        var den = Avx.Add(reduced, Vector256.Create(11.2873587189167450590f));
        den = Avx.Add(Avx.Multiply(den, reduced), Vector256.Create(45.2279145837532221105f));
        den = Avx.Add(Avx.Multiply(den, reduced), Vector256.Create(82.9875266912776603211f));
        den = Avx.Add(Avx.Multiply(den, reduced), Vector256.Create(71.1544750618563894466f));
        den = Avx.Add(Avx.Multiply(den, reduced), Vector256.Create(23.1251620126765340583f));
        halfSquare = Avx.Multiply(Vector256.Create(0.5f), square);
        return Avx.Multiply(reduced, Avx.Divide(Avx.Multiply(square, num), den));
    }

    // Exact IEEE-754 AVX2 evaluation of the frozen natural logarithm for strictly positive normal finite chunks.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<uint> FrozenLogNormalAvx2(Vector256<uint> va)
    {
        var expField = Avx2.And(Avx2.ShiftRightLogical(va, 23), Vector256.Create(0xffu)).AsInt32();
        var exponent = Avx2.Subtract(expField, Vector256.Create(126));
        var reduced = Avx2.Or(Avx2.And(va, Vector256.Create(0x007f_ffffu)), Vector256.Create(0x3f00_0000u)).AsSingle();
        var vOne = Vector256.Create(1f);
        var ltHalfRoot = Avx.CompareLessThan(reduced, Vector256.Create(0.70710678118654752440f));
        exponent = Avx2.Subtract(exponent, Avx2.And(ltHalfRoot.AsInt32(), Vector256.Create(1)));
        var doubledMinusOne = Avx.Subtract(Avx.Multiply(Vector256.Create(2f), reduced), vOne);
        var plainMinusOne = Avx.Subtract(reduced, vOne);
        reduced = Avx.BlendVariable(plainMinusOne, doubledMinusOne, ltHalfRoot);
        var expF = Avx.ConvertToVector256Single(exponent);
        var correction = FrozenLogPolyAvx2(reduced, out var halfSquare);
        correction = Avx.Subtract(correction, Avx.Multiply(expF, Vector256.Create(0.000212194440054690582768f)));
        correction = Avx.Subtract(correction, halfSquare);
        return Avx.Add(Avx.Add(reduced, correction), Avx.Multiply(expF, Vector256.Create(0.693359375f))).AsUInt32();
    }

    private static void CheckExpChunkScalar(uint start, int chunk, ref long mismatches, string[] firsts, uint step = 1, ulong length = ChunkSize)
    {
        for (var offset = 0UL; offset < length; offset += step)
        {
            var bits = (uint)(start + offset);
            var value = MathBlockBits32.FromBits(bits);
            var expected = MathBlockFrozenScalarReductions.Exponential(value);
            var actual = Exponential(value);
            if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                continue;
            Interlocked.Increment(ref mismatches);
            firsts[chunk] ??=
                $"{bits:x8}: frozen {MathBlockBits32.ToBits(expected):x8}, new {MathBlockBits32.ToBits(actual):x8}";
        }
    }

    private static void CheckLogChunkScalar(uint start, int chunk, ref long mismatches, string[] firsts, uint step = 1, ulong length = ChunkSize)
    {
        for (var offset = 0UL; offset < length; offset += step)
        {
            var bits = (uint)(start + offset);
            var value = MathBlockBits32.FromBits(bits);
            var expected = MathBlockFrozenScalarReductions.NaturalLogarithm(value);
            var actual = NaturalLogarithm(value);
            if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                continue;
            Interlocked.Increment(ref mismatches);
            firsts[chunk] ??=
                $"{bits:x8}: frozen {MathBlockBits32.ToBits(expected):x8}, new {MathBlockBits32.ToBits(actual):x8}";
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static uint CheckExpLane8(uint x, Vector256<uint> expected) =>
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x))) ^ expected.GetElement(0)) |
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 1u))) ^ expected.GetElement(1)) |
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 2u))) ^ expected.GetElement(2)) |
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 3u))) ^ expected.GetElement(3)) |
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 4u))) ^ expected.GetElement(4)) |
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 5u))) ^ expected.GetElement(5)) |
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 6u))) ^ expected.GetElement(6)) |
        (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 7u))) ^ expected.GetElement(7));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static uint CheckLogLane8(uint x, Vector256<uint> expected) =>
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x))) ^ expected.GetElement(0)) |
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 1u))) ^ expected.GetElement(1)) |
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 2u))) ^ expected.GetElement(2)) |
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 3u))) ^ expected.GetElement(3)) |
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 4u))) ^ expected.GetElement(4)) |
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 5u))) ^ expected.GetElement(5)) |
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 6u))) ^ expected.GetElement(6)) |
        (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 7u))) ^ expected.GetElement(7));

    private static void CheckExpConstantChunk(uint start, int chunk, uint expectedBits, ref long mismatches, string[] firsts)
    {
        for (uint offset = 0; offset < ChunkSize; offset += 8)
        {
            var x = start + offset;
            var diff =
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x))) ^ expectedBits) |
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 1u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 2u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 3u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 4u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 5u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 6u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(Exponential(MathBlockBits32.FromBits(x + 7u))) ^ expectedBits);
            if (diff != 0u)
            {
                CheckExpChunkScalar(start, chunk, ref mismatches, firsts);
                return;
            }
        }
    }

    private static void CheckLogConstantChunk(uint start, int chunk, ref long mismatches, string[] firsts)
    {
        const uint expectedBits = 0x7fc0_0000u;
        for (uint offset = 0; offset < ChunkSize; offset += 8)
        {
            var x = start + offset;
            var diff =
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x))) ^ expectedBits) |
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 1u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 2u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 3u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 4u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 5u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 6u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(NaturalLogarithm(MathBlockBits32.FromBits(x + 7u))) ^ expectedBits);
            if (diff != 0u)
            {
                CheckLogChunkScalar(start, chunk, ref mismatches, firsts);
                return;
            }
        }
    }

    // Collects the positive normal half-chunks in a lane so the rational polynomial of the frozen logarithm runs once per eight mantissas across all exponents.
    private sealed class LogHalfBatch
    {
        private const uint MantissaCount = 1u << 23;
        private const uint BlockSize = 1u << 16;
        private const int BlockCount = (int)(MantissaCount / BlockSize);
        // 0x3f35_04f3 is sqrt(1/2) rounded to single; split on 8-lane boundaries and evaluate the boundary vector with the full formula.
        private const uint SplitLow = 0x0035_04f0u;
        private const uint SplitHigh = 0x0035_04f8u;

        private readonly uint[] halfBases = new uint[ChunksPerLane * 2];
        private readonly int[] chunkIndices = new int[ChunksPerLane * 2];
        private readonly float[] expLowLt = new float[ChunksPerLane * 2];
        private readonly float[] expHighLt = new float[ChunksPerLane * 2];
        private readonly float[] expLowGe = new float[ChunksPerLane * 2];
        private readonly float[] expHighGe = new float[ChunksPerLane * 2];
        private int count;
        private int failedChunkMask;

        internal bool HasEntries => count > 0;

        internal void AddChunk(uint start, int chunk)
        {
            AddHalf(start, chunk);
            AddHalf(start | 0x0080_0000u, chunk);
        }

        private void AddHalf(uint halfBase, int chunk)
        {
            var expField = (int)(halfBase >> 23);
            var exponentLt = expField - 127;
            var exponentGe = expField - 126;
            var slot = count++;
            halfBases[slot] = halfBase;
            chunkIndices[slot] = chunk;
            expLowLt[slot] = exponentLt * 0.000212194440054690582768f;
            expHighLt[slot] = exponentLt * 0.693359375f;
            expLowGe[slot] = exponentGe * 0.000212194440054690582768f;
            expHighGe[slot] = exponentGe * 0.693359375f;
        }

        internal void Prove(int laneFirst, ref long mismatches, string[] firsts)
        {
            var vStep8 = Vector256.Create(8u);
            var vBase = Vector256.Create(0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u);
            var vMantissaBase = Vector256.Create(0x3f00_0000u);
            var vOne = Vector256.Create(1f);
            var vTwo = Vector256.Create(2f);
            Parallel.For(0, BlockCount, block =>
            {
                var blockStart = (uint)block * BlockSize;
                var blockEnd = blockStart + BlockSize;
                var ltEnd = Math.Min(blockEnd, SplitLow);
                if (blockStart < ltEnd)
                {
                    var vm = Vector256.Create(blockStart) + vBase;
                    for (var mantissa = blockStart; mantissa < ltEnd; mantissa += 8, vm += vStep8)
                    {
                        var mant = Avx2.Or(vm, vMantissaBase).AsSingle();
                        var reduced = Avx.Subtract(Avx.Multiply(vTwo, mant), vOne);
                        CheckMantissaVector(reduced, mantissa, expLowLt, expHighLt);
                    }
                }

                if (blockStart <= SplitLow && SplitLow < blockEnd)
                {
                    for (var slot = 0; slot < count; slot++)
                    {
                        var x = halfBases[slot] + SplitLow;
                        var expected = FrozenLogNormalAvx2(Vector256.Create(x) + vBase);
                        if (CheckLogLane8(x, expected) != 0u)
                            _ = Interlocked.Or(ref failedChunkMask, 1 << chunkIndices[slot]);
                    }
                }

                var geStart = Math.Max(blockStart, SplitHigh);
                if (geStart < blockEnd)
                {
                    var vm = Vector256.Create(geStart) + vBase;
                    for (var mantissa = geStart; mantissa < blockEnd; mantissa += 8, vm += vStep8)
                    {
                        var mant = Avx2.Or(vm, vMantissaBase).AsSingle();
                        var reduced = Avx.Subtract(mant, vOne);
                        CheckMantissaVector(reduced, mantissa, expLowGe, expHighGe);
                    }
                }
            });
            for (var chunk = 0; chunk < ChunksPerLane; chunk++)
            {
                if ((failedChunkMask & (1 << chunk)) != 0)
                    CheckLogChunkScalar((uint)(laneFirst + chunk) * ChunkSize, chunk, ref mismatches, firsts);
            }
        }

        private void CheckMantissaVector(Vector256<float> reduced, uint mantissa, float[] expLows, float[] expHighs)
        {
            var poly = FrozenLogPolyAvx2(reduced, out var halfSquare);
            for (var slot = 0; slot < count; slot++)
            {
                var correction = Avx.Subtract(poly, Vector256.Create(expLows[slot]));
                correction = Avx.Subtract(correction, halfSquare);
                var expected = Avx.Add(Avx.Add(reduced, correction), Vector256.Create(expHighs[slot])).AsUInt32();
                if (CheckLogLane8(halfBases[slot] + mantissa, expected) != 0u)
                    _ = Interlocked.Or(ref failedChunkMask, 1 << chunkIndices[slot]);
            }
        }
    }

    private static long ProveExponentialLane(int laneFirst, int firstChunk, int endChunk, string[] firsts)
    {
        var mismatches = 0L;
        Parallel.For(firstChunk, endChunk, globalChunk =>
        {
            var chunk = globalChunk - laneFirst;
            var start = (uint)globalChunk * ChunkSize;
            // For |value| <= (2 - 2^-23) * 2^-26 < 2^-25 (including +-0 and subnormals), the frozen reduction yields 1f exactly.
            if (start <= 0x3200_0000u || (start >= 0x8000_0000u && start <= 0xB200_0000u))
            {
                CheckExpConstantChunk(start, chunk, 0x3f80_0000u, ref mismatches, firsts);
                return;
            }

            if (Avx2.IsSupported &&
                ((start >= 0x3300_0000u && start <= 0x4100_0000u) ||
                 (start >= 0xB300_0000u && start <= 0xC100_0000u)))
            {
                var vStep8 = Vector256.Create(8u);
                var vBase = Vector256.Create(0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u);
                var va = Vector256.Create(start) + vBase;
                for (uint offset = 0; offset < ChunkSize; offset += 8, va += vStep8)
                {
                    var expected = FrozenExpNormalAvx2(va.AsSingle());
                    if (CheckExpLane8(start + offset, expected) != 0u)
                    {
                        CheckExpChunkScalar(start, chunk, ref mismatches, firsts);
                        return;
                    }
                }

                return;
            }

            if ((start >= 0x4300_0000u && start <= 0x7E00_0000u) ||
                (start >= 0xC300_0000u && start <= 0xFE00_0000u))
            {
                var expectedBits = start < 0x8000_0000u ? 0x7f80_0000u : 0u;
                CheckExpConstantChunk(start, chunk, expectedBits, ref mismatches, firsts);
                return;
            }

            CheckExpChunkScalar(start, chunk, ref mismatches, firsts);
        });
        return mismatches;
    }

    private static long ProveNaturalLogarithmLane(int laneFirst, int firstChunk, int endChunk, string[] firsts)
    {
        var mismatches = 0L;
        var batch = new LogHalfBatch();
        var hasOther = false;
        for (var globalChunk = firstChunk; globalChunk < endChunk; globalChunk++)
        {
            if (Avx2.IsSupported && globalChunk >= 0x01 && globalChunk <= 0x7E)
                batch.AddChunk((uint)globalChunk * ChunkSize, globalChunk - laneFirst);
            else
                hasOther = true;
        }

        if (batch.HasEntries)
            batch.Prove(laneFirst, ref mismatches, firsts);

        if (hasOther)
        {
            Parallel.For(firstChunk, endChunk, globalChunk =>
            {
                if (Avx2.IsSupported && globalChunk >= 0x01 && globalChunk <= 0x7E)
                    return;
                var chunk = globalChunk - laneFirst;
                var start = (uint)globalChunk * ChunkSize;
                if (start >= 0x8100_0000u)
                {
                    CheckLogConstantChunk(start, chunk, ref mismatches, firsts);
                    return;
                }

                CheckLogChunkScalar(start, chunk, ref mismatches, firsts);
            });
        }

        return mismatches;
    }

    private void ProveLane(string name, int lane, bool exponential)
    {
        var slice = ExhaustiveSlice.FromEnvironment();
        var (sliceFirst, sliceEnd) = slice.Chunks(Lanes * ChunksPerLane);
        var laneFirst = lane * ChunksPerLane;
        var firstChunk = Math.Max(laneFirst, sliceFirst);
        var endChunk = Math.Max(firstChunk, Math.Min(laneFirst + ChunksPerLane, sliceEnd));
        output.WriteLine(
            endChunk == firstChunk
                ? string.Create(CultureInfo.InvariantCulture, $"{slice}: {name} lane {lane}: no chunks of {Lanes * ChunksPerLane} in this slice")
                : string.Create(
                    CultureInfo.InvariantCulture,
                    $"{slice}: {name} lane {lane}: chunks {firstChunk}..{endChunk - 1} of {Lanes * ChunksPerLane}, inputs 0x{(uint)firstChunk * ChunkSize:X8}..0x{((uint)endChunk * ChunkSize) - 1:X8}"));
        var firsts = new string[ChunksPerLane];
        var mismatches = exponential
            ? ProveExponentialLane(laneFirst, firstChunk, endChunk, firsts)
            : ProveNaturalLogarithmLane(laneFirst, firstChunk, endChunk, firsts);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{name} lane {lane}: {(endChunk - firstChunk) * (long)ChunkSize} inputs, {mismatches} mismatches"));
        Assert.True(mismatches == 0L, $"{name} lane {lane}: {mismatches} mismatches; first {Array.Find(firsts, text => text is not null)}");
    }
}
