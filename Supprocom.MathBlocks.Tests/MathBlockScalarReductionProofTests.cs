using System.Globalization;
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
    private const int TimedRows = 10_000_000;
    private const int Repeats = 7;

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
        ProveLane("exponential", lane, MathBlockScalar.Exponential, MathBlockFrozenScalarReductions.Exponential);

    /// <summary>Compares the natural logarithm with the frozen one over one sixteenth of the 2^32 single bit patterns.</summary>
    [Theory]
    [Trait("Category", "Exhaustive")]
    [MemberData(nameof(LaneNumbers))]
    public void NaturalLogarithmMatchesTheFrozenImplementationOverEveryBitPattern(int lane) =>
        ProveLane("natural logarithm", lane, MathBlockScalar.NaturalLogarithm, MathBlockFrozenScalarReductions.NaturalLogarithm);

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

    /// <summary>Times the exponential, natural logarithm and power, new against frozen, over 10^7 random inputs per function and class, best of 7, and writes the table to MATHBLOCKS_REDUCTION_TIMING_TSV when it is set.</summary>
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

        var table = new StringBuilder("function\tclass\tnew_ns_per_row\tfrozen_ns_per_row\n");
        TimeUnary(table, "exponential", "typical [-105, 89]", typicalExponent, MathBlockScalar.Exponential, MathBlockFrozenScalarReductions.Exponential);
        TimeUnary(table, "exponential", "all bit patterns", anyBits, MathBlockScalar.Exponential, MathBlockFrozenScalarReductions.Exponential);
        TimeUnary(table, "natural logarithm", "typical (0, 1e4]", positiveTypical, MathBlockScalar.NaturalLogarithm, MathBlockFrozenScalarReductions.NaturalLogarithm);
        TimeUnary(table, "natural logarithm", "all positive bit patterns", positiveBits, MathBlockScalar.NaturalLogarithm, MathBlockFrozenScalarReductions.NaturalLogarithm);
        TimeBinary(table, positiveTypical, exponents);
        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_REDUCTION_TIMING_TSV");
        if (!string.IsNullOrEmpty(path))
            File.WriteAllText(path, table.ToString());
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

    private void ProveLane(string name, int lane, Func<float, float> current, Func<float, float> frozen)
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
        var mismatches = 0L;
        var firsts = new string[ChunksPerLane];
        Parallel.For(firstChunk, endChunk, globalChunk =>
        {
            var chunk = globalChunk - laneFirst;
            var start = (uint)globalChunk * ChunkSize;
            for (uint offset = 0; offset < ChunkSize; offset++)
            {
                var value = MathBlockBits32.FromBits(start + offset);
                var expected = frozen(value);
                var actual = current(value);
                if (MathBlockBits32.ToBits(expected) == MathBlockBits32.ToBits(actual))
                    continue;
                Interlocked.Increment(ref mismatches);
                firsts[chunk] ??=
                    $"{start + offset:x8}: frozen {MathBlockBits32.ToBits(expected):x8}, new {MathBlockBits32.ToBits(actual):x8}";
            }
        });
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{name} lane {lane}: {(endChunk - firstChunk) * (long)ChunkSize} inputs, {mismatches} mismatches"));
        Assert.True(mismatches == 0L, $"{name} lane {lane}: {mismatches} mismatches; first {Array.Find(firsts, text => text is not null)}");
    }

    private void TimeUnary(StringBuilder table, string function, string className, float[] values, Func<float, float> current, Func<float, float> frozen)
    {
        var currentNs = Measure(values, current);
        var frozenNs = Measure(values, frozen);
        var line = string.Create(CultureInfo.InvariantCulture, $"{function}\t{className}\t{currentNs:F2}\t{frozenNs:F2}\n");
        table.Append(line);
        output.WriteLine(line.TrimEnd());
    }

    private void TimeBinary(StringBuilder table, float[] values, float[] exponents)
    {
        var currentNs = MeasureBinary(values, exponents, MathBlockScalar.Power);
        var frozenNs = MeasureBinary(values, exponents, MathBlockFrozenScalarReductions.Power);
        var line = string.Create(CultureInfo.InvariantCulture, $"power\tpositive (0, 1e4] to non-integer exponents in [-10, 10]\t{currentNs:F2}\t{frozenNs:F2}\n");
        table.Append(line);
        output.WriteLine(line.TrimEnd());
    }

    private static double Measure(float[] values, Func<float, float> function)
    {
        var best = double.MaxValue;
        var sink = 0u;
        for (var repeat = 0; repeat < Repeats + 1; repeat++)
        {
            var started = System.Diagnostics.Stopwatch.GetTimestamp();
            for (var index = 0; index < values.Length; index++)
                sink += MathBlockBits32.ToBits(function(values[index]));
            var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
            if (repeat > 0 && elapsed < best)
                best = elapsed;
        }

        GC.KeepAlive(sink.ToString(CultureInfo.InvariantCulture));
        return best;
    }

    private static double MeasureBinary(float[] values, float[] exponents, Func<float, float, float> function)
    {
        var best = double.MaxValue;
        var sink = 0u;
        for (var repeat = 0; repeat < Repeats + 1; repeat++)
        {
            var started = System.Diagnostics.Stopwatch.GetTimestamp();
            for (var index = 0; index < values.Length; index++)
                sink += MathBlockBits32.ToBits(function(values[index], exponents[index]));
            var elapsed = System.Diagnostics.Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000_000.0 / values.Length;
            if (repeat > 0 && elapsed < best)
                best = elapsed;
        }

        GC.KeepAlive(sink.ToString(CultureInfo.InvariantCulture));
        return best;
    }
}
