using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// statistics.pseudomedian and its window forms take the values at a fixed number of ranks of the sorted data and a narrow
/// band of their pair averages, and check that estimate by one count over the data's pairs (MathBlockPseudomedian). These tests hold them to the median of all pair averages, which only
/// this class computes.
/// </summary>
public sealed class MathBlockWindowPseudomedianTests(ITestOutputHelper output)
{
    private const string Source = "statistics.pseudomedian";

    // The largest error measured over the window's spread on the data kinds below (mixed w=24 reaches 0.0627 on a discrete 0.5 plateau, mean 0.00104).
    private const double LargestError = 0.05;
    private const double MixedLargestError = 0.07;

    // The largest error allowed on two levels with small noise near a jump.
    private const double NearJumpError = 0.01;

    private static readonly Type PseudomedianCore = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockPseudomedian", throwOnError: true)!;

    // The number of samples, the constant of the shared core.
    private static readonly int Samples = (int)PseudomedianCore
        .GetField("Samples", BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;

    private static readonly MethodInfo RankMethod = PseudomedianCore
        .GetMethod("Rank", BindingFlags.Static | BindingFlags.NonPublic)!;

    private static readonly MethodInfo ValueMethod = PseudomedianCore
        .GetMethod("Value", BindingFlags.Static | BindingFlags.NonPublic)!;

    /// <summary>Up to as many values as there are samples the operation and the window form are exact.</summary>
    [Fact]
    public void RowsUpToTheSampleCountAreExact()
    {
        var random = new Random(97);
        var operation = MathBlockCatalog.Standard.Get(Source, 2);
        for (var width = 1; width <= Samples; width++)
        {
            var series = new float[2_000];
            for (var row = 0; row < series.Length; row++)
                series[row] = (row / 500) switch
                {
                    0 => random.NextSingle(),
                    1 => (float)Math.Tan(Math.PI * (random.NextDouble() - 0.5)),
                    2 => random.Next(5),
                    _ => random.Next(2) == 0 ? BitConverter.Int32BitsToSingle(random.Next(0, 6)) : -random.NextSingle() * 1e38f
                };
            var values = Run(series, width);
            var scratch = new float[width];
            for (var row = width - 1; row < series.Length; row++)
            {
                var window = series.AsSpan(row - width + 1, width);
                var exact = ExactPairAverageMedian(window, scratch);
                var alone = operation.Evaluate([MathBlockValue.Vector(window.ToArray())]).AsScalar();
                Assert.True(exact == values[row] && exact == alone, $"w={width} row {row}: {values[row]:G9} and {alone:G9}, exact {exact:G9}.");
            }
        }
    }

    /// <summary>A window's value is the value of the operation on that window.</summary>
    [Theory]
    [InlineData(17)]
    [InlineData(89)]
    [InlineData(256)]
    [InlineData(1_024)]
    public void EveryRowIsTheOperationOnItsWindow(int width)
    {
        var series = Series("mixed", width + 500, width);
        var values = Run(series, width);
        var operation = MathBlockCatalog.Standard.Get(Source, 2);
        for (var row = width - 1; row < series.Length; row++)
        {
            var alone = operation.Evaluate([MathBlockValue.Vector(series.AsSpan(row - width + 1, width).ToArray())]).AsScalar();
            Assert.True(alone == values[row], $"w={width} row {row}: {values[row]:G9}, operation {alone:G9}.");
        }
    }

    /// <summary>The largest and the mean error over the window's spread, per kind of data, written to the test output.</summary>
    [Theory]
    [InlineData("noise")]
    [InlineData("trend")]
    [InlineData("cauchy")]
    [InlineData("clusters")]
    [InlineData("two")]
    [InlineData("three")]
    [InlineData("mixed")]
    public void ErrorOverTheWindowSpreadIsWithinItsBound(string kind)
    {
        const int Windows = 500;
        var lines = new List<string>();
        var within = true;
        foreach (var width in new[] { 13, 17, 24, 32, 64, 89, 128, 256 })
        {
            var series = Series(kind, Windows + width - 1, width);
            var values = Run(series, width);
            var scratch = new float[width];
            var largest = 0.0;
            var sum = 0.0;
            for (var start = 0; start < Windows; start++)
            {
                var window = series.AsSpan(start, width);
                var spread = Spread(window);
                var error = spread > 0 ? Math.Abs((double)values[start + width - 1] - ExactPairAverageMedian(window, scratch)) / spread : 0.0;
                largest = Math.Max(largest, error);
                sum += error;
            }

            var limit = string.Equals(kind, "mixed", StringComparison.Ordinal) ? MixedLargestError : LargestError;
            lines.Add($"{kind} w={width}: largest {largest:G3}, mean {sum / Windows:G3} of the window's spread");
            within &= largest <= limit + 1e-6;
        }

        var text = string.Join(Environment.NewLine, lines);
        output.WriteLine(text);
        Assert.True(within, text);
    }

    /// <summary>
    /// The root mean square of the error against the median of all pair averages stays below the given share of the standard
    /// deviation of the exact values, over windows that do not overlap; the measured ratios are written to the test output.
    /// </summary>
    /// <param name="kind">The kind of noise.</param>
    /// <param name="bound">The share of the standard deviation that the error stays below.</param>
    [Theory]
    [InlineData("uniform", 0.2)]
    [InlineData("normal", 0.2)]
    [InlineData("student-t", 0.2)]
    [InlineData("exponential", 0.2)]
    public void ErrorIsBelowTheBoundShareOfTheVariationOfTheExactValue(string kind, double bound)
    {
        const int Windows = 400;
        var lines = new List<string>();
        var within = true;
        // Width 17 is the first that is not exact.
        foreach (var width in new[] { Samples + 1, 24, 89, 256 })
        {
            var series = NoiseSeries(kind, Windows * width, 41 + width);
            var values = Run(series, width);
            var scratch = new float[width];
            var results = new float[Windows];
            var exact = new float[Windows];
            for (var window = 0; window < Windows; window++)
            {
                var start = window * width;
                results[window] = values[start + width - 1];
                exact[window] = ExactPairAverageMedian(series.AsSpan(start, width), scratch);
            }

            var ratio = ErrorOverExactVariation(results, exact);
            lines.Add($"{kind} w={width}: error {ratio:G3} of the exact value's standard deviation");
            within &= ratio < bound;
        }

        var text = string.Join(Environment.NewLine, lines);
        output.WriteLine(text);
        Assert.True(within, text);
    }

    /// <summary>
    /// Two levels with small noise, in shares near the two at which the median jumps between a level and the level between them
    /// (0.293 and 0.707): the largest error over the window's spread stays at or below NearJumpError.
    /// </summary>
    [Theory]
    [InlineData(17)]
    [InlineData(89)]
    [InlineData(256)]
    public void WindowsNearTheJumpKeepTheirLevel(int width)
    {
        var random = new Random(7 + width);
        var scratch = new float[width];
        var largest = 0.0;
        for (var window = 0; window < 500; window++)
        {
            // Shares 0.27 to 0.32 and 0.69 to 0.73.
            var share = window % 2 == 0 ? 0.27 + (0.05 * random.NextDouble()) : 0.69 + (0.04 * random.NextDouble());
            var ones = (int)Math.Round(share * width, MidpointRounding.ToEven);
            var values = new float[width];
            for (var index = 0; index < width; index++)
                values[index] = (0.01f * random.NextSingle()) + (index < ones ? 1f : 0f);
            random.Shuffle(values);
            var spread = Spread(values);
            largest = Math.Max(largest, Math.Abs((double)Run(values, width)[width - 1] - ExactPairAverageMedian(values, scratch)) / spread);
        }

        output.WriteLine($"w={width}: largest {largest:G3} of the window's spread");
        Assert.True(largest <= NearJumpError, $"w={width}: largest {largest:G3}.");
    }

    /// <summary>Negated data gives the negated result.</summary>
    [Theory]
    [InlineData(5)]
    [InlineData(13)]
    [InlineData(17)]
    [InlineData(89)]
    [InlineData(256)]
    public void NegatedDataNegatesTheResult(int width)
    {
        foreach (var kind in new[] { "noise", "cauchy", "clusters", "two", "three", "mixed" })
        {
            var series = Series(kind, width + 2_000, width);
            var values = Run(series, width);
            var negated = Run([.. series.Select(value => -value)], width);
            for (var row = width - 1; row < series.Length; row++)
                Assert.True(negated[row] == -values[row], $"{kind} w={width} row {row}: {negated[row]:G9}, not minus {values[row]:G9}.");
        }
    }

    /// <summary>A shift that is exact in float, of data whose pair averages stay exact, shifts the result by it.</summary>
    [Theory]
    [InlineData(5)]
    [InlineData(17)]
    [InlineData(89)]
    [InlineData(256)]
    public void AnExactShiftShiftsTheResult(int width)
    {
        const float Shift = 4096f;
        var random = new Random(width);
        var series = new float[width + 2_000];
        for (var row = 0; row < series.Length; row++)
            series[row] = random.Next(-1_000, 1_000);
        var values = Run(series, width);
        var shifted = Run([.. series.Select(value => value + Shift)], width);
        for (var row = width - 1; row < series.Length; row++)
            Assert.True(shifted[row] == values[row] + Shift, $"w={width} row {row}: {shifted[row]:G9}, not {values[row]:G9} + {Shift}.");
    }

    /// <summary>Measures 16 versus 32 samples over the window spread on the shared core and writes the comparison to the test output.</summary>
    [Fact]
    public void MeasureSixteenVsThirtyTwoSamples()
    {
        var lines = new List<string>();
        var ok = true;
        foreach (var kind in new[] { "noise", "trend", "cauchy", "clusters", "two", "three", "mixed" })
        {
            foreach (var width in new[] { 32, 89, 256 })
            {
                var (line, within) = MeasureKindWidth(kind, width);
                lines.Add(line);
                ok &= within;
            }
        }

        var text = string.Join(Environment.NewLine, lines);
        output.WriteLine(text);
        Assert.True(ok, text);
    }

    private static (string Line, bool Within) MeasureKindWidth(string kind, int width)
    {
        const int Windows = 200;
        var series = Series(kind, Windows + width - 1, width);
        var values16 = Run(series, width);
        var ranks16 = SampleRanks(16, width);
        var ranks32 = SampleRanks(32, width);
        var samples16 = new float[16];
        var samples32 = new float[32];
        var sorted = new float[width];
        var exactScratch = new float[width];
        var largest16 = 0.0;
        var largest32 = 0.0;
        var sum16 = 0.0;
        var sum32 = 0.0;
        var matchesRun = true;
        for (var start = 0; start < Windows; start++)
        {
            for (var index = 0; index < width; index++)
                sorted[index] = series[start + index] + 0.0f;
            Array.Sort(sorted);
            var spread = (double)sorted[width - 1] - sorted[0];
            var exact = ExactPairAverageMedian(sorted, exactScratch);
            var estimate16 = EvaluateSampleCount(sorted, width, 16, ranks16, samples16);
            var estimate32 = EvaluateSampleCount(sorted, width, 32, ranks32, samples32);
            matchesRun &= estimate16 == values16[start + width - 1];
            var error16 = spread > 0 ? Math.Abs((double)estimate16 - exact) / spread : 0.0;
            var error32 = spread > 0 ? Math.Abs((double)estimate32 - exact) / spread : 0.0;
            largest16 = Math.Max(largest16, error16);
            largest32 = Math.Max(largest32, error32);
            sum16 += error16;
            sum32 += error32;
        }

        var within = matchesRun && largest16 <= LargestError + 1e-6 && double.IsFinite(largest32) && largest32 >= 0.0;
        var line = $"{kind} w={width}: 16 samples largest {largest16:G3} mean {sum16 / Windows:G3}; 32 samples largest {largest32:G3} mean {sum32 / Windows:G3}";
        return (line, within);
    }

    private static int[] SampleRanks(int sampleCount, int width)
    {
        var ranks = new int[sampleCount];
        for (var index = 0; index < sampleCount; index++)
            ranks[index] = (int)RankMethod.Invoke(null, [index, sampleCount, width])!;
        return ranks;
    }

    private static unsafe float EvaluateSampleCount(float[] sorted, int width, int sampleCount, int[] ranks, float[] samples)
    {
        for (var index = 0; index < sampleCount; index++)
            samples[index] = sorted[ranks[index]] + 0.0f;
        fixed (float* samplePointer = samples)
        fixed (float* sortedPointer = sorted)
        {
            return (float)ValueMethod.Invoke(
                null,
                [
                    Pointer.Box(samplePointer, typeof(float*)),
                    sampleCount,
                    width,
                    Pointer.Box(sortedPointer, typeof(float*)),
                    Pointer.Box(null, typeof(ulong*)),
                    0,
                    0,
                    width - 1
                ])!;
        }
    }

    private static float[] Run(float[] series, int width) => Form(Source).Evaluate(
        [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]).AsVector().ToArray();

    private static double Spread(ReadOnlySpan<float> window)
    {
        var min = window[0];
        var max = window[0];
        for (var index = 1; index < window.Length; index++)
        {
            var value = window[index];
            if (value < min)
                min = value;
            if (value > max)
                max = value;
        }

        return (double)max - min;
    }

    // two and three: windows of two or three different values, in proportions that change along the series.
    private static float[] Series(string kind, int count, int seed)
    {
        var random = new Random(41 + seed);
        var series = new float[count];
        var share = 0.5;
        for (var row = 0; row < count; row++)
        {
            if (row % 64 == 0)
                share = random.NextDouble();
            series[row] = kind switch
            {
                "noise" => 100f + (random.NextSingle() * 10f),
                "trend" => (float)((0.5 * row) + (3 * random.NextDouble())),
                "cauchy" => (float)Math.Tan(Math.PI * (random.NextDouble() - 0.5)),
                "clusters" => (0.01f * random.NextSingle()) + (random.NextDouble() < share ? 1f : 0f),
                "two" => random.NextDouble() < share ? 1f : 0f,
                "three" => random.NextDouble() < share ? 1f : (random.Next(2) == 0 ? 0f : 0.1f),
                _ => random.Next(5) switch { 0 => 0f, 1 => -0f, 2 => -1f, 3 => 1f, _ => random.NextSingle() - 0.5f }
            };
        }

        return series;
    }

    // The exact median of all pair averages (v[i] + v[j]) / 2 with i <= j, with zeros held as +0.
    private static float ExactPairAverageMedian(ReadOnlySpan<float> values, float[]? scratch = null)
    {
        var count = values.Length;
        if (count == 1)
            return ((values[0] + 0.0f) + (values[0] + 0.0f)) * 0.5f;

        var sorted = scratch is not null && scratch.Length >= count ? scratch : new float[count];
        for (var index = 0; index < count; index++)
            sorted[index] = values[index] + 0.0f;
        Array.Sort(sorted, 0, count);

        var totalPairs = ((long)count * (count + 1)) >> 1;
        var lowerRank = (totalPairs - 1) >> 1;
        var upperRank = totalPairs >> 1;

        var minKey = MagnitudeOrderKey((sorted[0] + sorted[0]) * 0.5f);
        var maxKey = MagnitudeOrderKey((sorted[count - 1] + sorted[count - 1]) * 0.5f);
        var lower = SelectPairAverageByRank(sorted, count, lowerRank, minKey, maxKey);
        var upper = lowerRank == upperRank ? lower : SelectPairAverageByRank(sorted, count, upperRank, MagnitudeOrderKey(lower), maxKey);
        if (lower == 0f && upper == 0f)
            return 0f;
        var sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }

    private static float SelectPairAverageByRank(float[] sorted, int count, long targetRank, uint low, uint high)
    {
        while (low < high)
        {
            var mid = low + ((high - low) >> 1);
            long notAbove = 0;
            var right = count - 1;
            for (var left = 0; left < count; left++)
            {
                var first = sorted[left];
                while (right >= left && MagnitudeOrderKey((first + sorted[right]) * 0.5f) > mid)
                    right--;
                if (right < left)
                    break;
                notAbove += right - left + 1;
            }

            if (notAbove <= targetRank)
                low = mid + 1u;
            else
                high = mid;
        }

        return FromMagnitudeOrderKey(low);
    }

    private static uint MagnitudeOrderKey(float value)
    {
        if (value == 0f)
            return 0x8000_0000u;
        var bits = (uint)BitConverter.SingleToInt32Bits(value);
        return (bits & 0x8000_0000u) != 0 ? (~bits) + 1u : bits | 0x8000_0000u;
    }

    private static float FromMagnitudeOrderKey(uint key)
    {
        if (key == 0x8000_0000u)
            return 0f;
        var bits = key > 0x8000_0000u ? key & 0x7fff_ffffu : ~(key - 1u);
        return BitConverter.Int32BitsToSingle((int)bits);
    }
}
