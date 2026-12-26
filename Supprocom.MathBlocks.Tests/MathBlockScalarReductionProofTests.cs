using System.Globalization;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;
using System.Text;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Proves the bit-level argument reduction and reconstruction of the single-precision exponential, natural logarithm and power bit for bit against the frozen implementation
/// (<see cref="MathBlockFrozenScalarReductions"/>), NaN payloads included, and times old against new.
/// </summary>
public sealed class MathBlockScalarReductionProofTests(ITestOutputHelper output)
{
    private const int Lanes = 16;
    private const int ChunksPerLane = 16;
    private const uint ChunkSize = 1u << 24;
    private const int RandomPairs = 100_000_000;
    private const int PairChunk = 1_000_000;
    private const int TimedRows = 1_000_000;
    private const int Rounds = 21;
    private uint sink;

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

    /// <summary>Compares the power with the frozen one over the class matrix of operands.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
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
                var actual = MathBlockScalar.Power(value, exponent);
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
        var mismatches = 0L;
        var firsts = new string[chunks];
        Parallel.For(firstChunk, endChunk, chunk =>
        {
            var random = new Random(20_261_202 + chunk);
            for (var index = 0; index < PairChunk; index++)
            {
                var value = DrawOperand(random, index & 3);
                var exponent = DrawOperand(random, (index >> 2) & 3);
                var expected = MathBlockFrozenScalarReductions.Power(value, exponent);
                var actual = MathBlockScalar.Power(value, exponent);
                if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                    continue;
                Interlocked.Increment(ref mismatches);
                firsts[chunk] ??= Describe(value, exponent, expected, actual);
            }
        });
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"power random: {(long)(endChunk - firstChunk) * PairChunk} pairs, {mismatches} mismatches"));
        Assert.True(mismatches == 0L, $"{mismatches} mismatches; first {Array.Find(firsts, text => text is not null)}");
    }

    /// <summary>
    /// Times the exponential, natural logarithm and power, new against frozen, per input class. Within each class the two sides alternate in 21 short rounds over the same input array (the first side alternates per round, both warmed up first);
    /// the table reports the median and minimum ns per row over the rounds and the median ratio, and is written to MATHBLOCKS_REDUCTION_TIMING_TSV when it is set.
    /// </summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void TimesTheBitLevelReductionsAgainstTheFrozenImplementation()
    {
        var random = new Random(20_261_202);
        var typicalExponent = new float[TimedRows];
        var anyBits = new float[TimedRows];
        var positiveTypical = new float[TimedRows];
        var positiveBits = new float[TimedRows];
        var exponents = new float[TimedRows];
        for (var index = 0; index < TimedRows; index++)
        {
            typicalExponent[index] = (float)((random.NextDouble() * 194.0) - 105.0);
            anyBits[index] = MathBlockBits32.FromBits((uint)random.NextInt64(0, 1L << 32));
            positiveTypical[index] = (float)(random.NextDouble() * 10_000.0);
            positiveBits[index] = MathBlockBits32.FromBits((uint)random.NextInt64(0, 1L << 32) & MathBlockBits32.MagnitudeMask);
            exponents[index] = (float)((random.NextDouble() * 20.0) - 10.0);
        }

        var table = new StringBuilder("function\tclass\trows\trounds\tnew_median_ns\tfrozen_median_ns\tnew_min_ns\tfrozen_min_ns\tratio_median\n");
        TimeExponential(table, "typical [-105, 89]", typicalExponent);
        TimeExponential(table, "all bit patterns", anyBits);
        TimeLogarithm(table, "typical (0, 1e4]", positiveTypical);
        TimeLogarithm(table, "all positive bit patterns", positiveBits);
        var spoof = MathBlockSpoofFrameColumns.Get();
        var logRatios = TileToTimedRows(spoof.Ratios.Select(MathBlockScalar.NaturalLogarithm).ToArray());
        var ratios = TileToTimedRows(spoof.Ratios);
        var prices = TileToTimedRows(spoof.Prices);
        TimeExponential(table, "spoof-exp-logratio", logRatios);
        TimeExponential(table, "spoof-price-level", prices);
        TimeLogarithm(table, "spoof-logratio", ratios);
        TimeLogarithm(table, "spoof-price-level", prices);

        TimeBinary(table, "positive (0, 1e4] to non-integer exponents in [-10, 10]", positiveTypical, exponents);

        var powerRandom = new Random(20_261_204);
        var bases = new float[TimedRows];
        var powers = new float[TimedRows];
        for (var index = 0; index < TimedRows; index++)
        {
            bases[index] = (float)(powerRandom.NextDouble() * 100.0);
            powers[index] = (float)Math.Round((powerRandom.NextDouble() * 20.0) - 10.0, 0, MidpointRounding.ToEven);
        }

        TimeBinary(table, "positive (0, 100] to integer exponents in [-10, 10]", bases, powers);
        for (var index = 0; index < TimedRows; index++)
        {
            bases[index] = (float)(1.0 + ((powerRandom.NextDouble() - 0.5) * 0.02));
            powers[index] = (float)((powerRandom.NextDouble() * 2_000.0) - 1_000.0);
        }

        TimeBinary(table, "base near 1 (1 +- 0.01) to exponents in [-1000, 1000]", bases, powers);
        for (var index = 0; index < TimedRows; index++)
        {
            var value = 1.5 + (powerRandom.NextDouble() * 2.5);
            bases[index] = (float)value;
            powers[index] = (float)((86.5 + (powerRandom.NextDouble() * 2.0)) / Math.Log(value));
        }

        TimeBinary(table, "large results near overflow (e^86.5 .. e^88.5)", bases, powers);
        for (var index = 0; index < TimedRows; index++)
        {
            bases[index] = (float)(-0.01 - (powerRandom.NextDouble() * 100.0));
            powers[index] = (float)Math.Round((powerRandom.NextDouble() * 20.0) - 10.0, 0, MidpointRounding.ToEven);
        }

        TimeBinary(table, "negative base [-100, -0.01] to integer exponents in [-10, 10]", bases, powers);
        float[] specials =
        [
            0f, -0f, 1f, -1f, 0.5f, -0.5f, 2f, -2f, float.PositiveInfinity, float.NegativeInfinity, float.NaN, float.MaxValue, float.MinValue, float.Epsilon,
        ];
        for (var index = 0; index < TimedRows; index++)
        {
            bases[index] = specials[powerRandom.Next(specials.Length)];
            powers[index] = specials[powerRandom.Next(specials.Length)];
        }

        TimeBinary(table, "special values (0, inf, NaN, +-1, +-0.5, +-2, extremes)", bases, powers);
        output.WriteLine($"sink {sink}");
        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_REDUCTION_TIMING_TSV");
        if (!string.IsNullOrEmpty(path))
            File.WriteAllText(path, table.ToString());
    }

    // The values repeated to TimedRows rows.
    private static float[] TileToTimedRows(float[] values)
    {
        var tiled = new float[TimedRows];
        for (var index = 0; index < tiled.Length; index++)
            tiled[index] = values[index % values.Length];
        return tiled;
    }

    private static float DrawOperand(Random random, int kind) => kind switch
    {
        0 => MathBlockBits32.FromBits((uint)random.NextInt64(0, 1L << 32)),
        1 => (float)((random.NextDouble() * 2_000.0) - 1_000.0),
        2 => (float)random.NextDouble() * 10f,
        _ => (float)Math.Round((random.NextDouble() * 40.0) - 20.0, random.Next(0, 3), MidpointRounding.ToEven),
    };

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

    private static void CheckExpChunkScalar(uint start, int chunk, ref long mismatches, string[] firsts)
    {
        for (uint offset = 0; offset < ChunkSize; offset++)
        {
            var value = MathBlockBits32.FromBits(start + offset);
            var expected = MathBlockFrozenScalarReductions.Exponential(value);
            var actual = MathBlockScalar.Exponential(value);
            if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                continue;
            Interlocked.Increment(ref mismatches);
            firsts[chunk] ??=
                $"{start + offset:x8}: frozen {MathBlockBits32.ToBits(expected):x8}, new {MathBlockBits32.ToBits(actual):x8}";
        }
    }

    private static void CheckLogChunkScalar(uint start, int chunk, ref long mismatches, string[] firsts)
    {
        for (uint offset = 0; offset < ChunkSize; offset++)
        {
            var value = MathBlockBits32.FromBits(start + offset);
            var expected = MathBlockFrozenScalarReductions.NaturalLogarithm(value);
            var actual = MathBlockScalar.NaturalLogarithm(value);
            if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                continue;
            Interlocked.Increment(ref mismatches);
            firsts[chunk] ??=
                $"{start + offset:x8}: frozen {MathBlockBits32.ToBits(expected):x8}, new {MathBlockBits32.ToBits(actual):x8}";
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static uint CheckExpLane8(uint x, Vector256<uint> expected) =>
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x))) ^ expected.GetElement(0)) |
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 1u))) ^ expected.GetElement(1)) |
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 2u))) ^ expected.GetElement(2)) |
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 3u))) ^ expected.GetElement(3)) |
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 4u))) ^ expected.GetElement(4)) |
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 5u))) ^ expected.GetElement(5)) |
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 6u))) ^ expected.GetElement(6)) |
        (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 7u))) ^ expected.GetElement(7));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static uint CheckLogLane8(uint x, Vector256<uint> expected) =>
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x))) ^ expected.GetElement(0)) |
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 1u))) ^ expected.GetElement(1)) |
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 2u))) ^ expected.GetElement(2)) |
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 3u))) ^ expected.GetElement(3)) |
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 4u))) ^ expected.GetElement(4)) |
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 5u))) ^ expected.GetElement(5)) |
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 6u))) ^ expected.GetElement(6)) |
        (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 7u))) ^ expected.GetElement(7));

    private static void CheckExpConstantChunk(uint start, int chunk, uint expectedBits, ref long mismatches, string[] firsts)
    {
        for (uint offset = 0; offset < ChunkSize; offset += 8)
        {
            var x = start + offset;
            var diff =
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 1u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 2u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 3u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 4u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 5u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 6u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.Exponential(MathBlockBits32.FromBits(x + 7u))) ^ expectedBits);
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
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 1u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 2u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 3u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 4u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 5u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 6u))) ^ expectedBits) |
                (MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(MathBlockBits32.FromBits(x + 7u))) ^ expectedBits);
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

    private void TimeExponential(StringBuilder table, string className, float[] values) =>
        Report(table, "exponential", className, values.Length, () => MeasureExpCurrent(values), () => MeasureExpFrozen(values));

    private void TimeLogarithm(StringBuilder table, string className, float[] values) =>
        Report(table, "natural logarithm", className, values.Length, () => MeasureLogCurrent(values), () => MeasureLogFrozen(values));

    private void TimeBinary(StringBuilder table, string className, float[] values, float[] exponents) =>
        Report(table, "power", className, values.Length, () => MeasurePowerCurrent(values, exponents), () => MeasurePowerFrozen(values, exponents));

    private void Report(StringBuilder table, string function, string className, int rows, Func<double> currentBlock, Func<double> frozenBlock)
    {
        for (var warm = 0; warm < 2; warm++)
        {
            currentBlock();
            frozenBlock();
        }

        var currentNs = new double[Rounds];
        var frozenNs = new double[Rounds];
        for (var round = 0; round < Rounds; round++)
        {
            if ((round & 1) == 0)
            {
                currentNs[round] = currentBlock();
                frozenNs[round] = frozenBlock();
            }
            else
            {
                frozenNs[round] = frozenBlock();
                currentNs[round] = currentBlock();
            }
        }

        Array.Sort(currentNs);
        Array.Sort(frozenNs);
        var currentMedian = currentNs[Rounds / 2];
        var frozenMedian = frozenNs[Rounds / 2];
        var line = string.Create(
            CultureInfo.InvariantCulture,
            $"{function}\t{className}\t{rows}\t{Rounds}\t{currentMedian:F2}\t{frozenMedian:F2}\t{currentNs[0]:F2}\t{frozenNs[0]:F2}\t{currentMedian / frozenMedian:F3}\n");
        table.Append(line);
        output.WriteLine(line.TrimEnd());
    }

    private double MeasureExpCurrent(float[] values)
    {
        var accumulated = 0u;
        var started = System.Diagnostics.Stopwatch.GetTimestamp();
        for (var index = 0; index < values.Length; index++)
            accumulated += MathBlockBits32.ToBits(MathBlockScalar.Exponential(values[index]));
        var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
        sink += accumulated;
        return elapsed;
    }

    private double MeasureExpFrozen(float[] values)
    {
        var accumulated = 0u;
        var started = System.Diagnostics.Stopwatch.GetTimestamp();
        for (var index = 0; index < values.Length; index++)
            accumulated += MathBlockBits32.ToBits(MathBlockFrozenScalarReductions.Exponential(values[index]));
        var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
        sink += accumulated;
        return elapsed;
    }

    private double MeasureLogCurrent(float[] values)
    {
        var accumulated = 0u;
        var started = System.Diagnostics.Stopwatch.GetTimestamp();
        for (var index = 0; index < values.Length; index++)
            accumulated += MathBlockBits32.ToBits(MathBlockScalar.NaturalLogarithm(values[index]));
        var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
        sink += accumulated;
        return elapsed;
    }

    private double MeasureLogFrozen(float[] values)
    {
        var accumulated = 0u;
        var started = System.Diagnostics.Stopwatch.GetTimestamp();
        for (var index = 0; index < values.Length; index++)
            accumulated += MathBlockBits32.ToBits(MathBlockFrozenScalarReductions.NaturalLogarithm(values[index]));
        var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
        sink += accumulated;
        return elapsed;
    }

    private double MeasurePowerCurrent(float[] values, float[] exponents)
    {
        var accumulated = 0u;
        var started = System.Diagnostics.Stopwatch.GetTimestamp();
        for (var index = 0; index < values.Length; index++)
            accumulated += MathBlockBits32.ToBits(MathBlockScalar.Power(values[index], exponents[index]));
        var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
        sink += accumulated;
        return elapsed;
    }

    private double MeasurePowerFrozen(float[] values, float[] exponents)
    {
        var accumulated = 0u;
        var started = System.Diagnostics.Stopwatch.GetTimestamp();
        for (var index = 0; index < values.Length; index++)
            accumulated += MathBlockBits32.ToBits(MathBlockFrozenScalarReductions.Power(values[index], exponents[index]));
        var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
        sink += accumulated;
        return elapsed;
    }
}
