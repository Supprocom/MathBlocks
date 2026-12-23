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

    // The largest error measured over the window's spread (its largest value minus its smallest), on windows of two and three
    // values.
    private const double LargestError = 0.05;

    // The largest error allowed on two levels with small noise near a jump.
    private const double NearJumpError = 0.01;

    // The number of samples, the constant of the shared core.
    private static readonly int Samples = (int)typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockPseudomedian", throwOnError: true)!
        .GetField("Samples", BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;

    /// <summary>Up to as many values as there are samples the operation and the window form are exact.</summary>
    [Fact]
    public void RowsUpToTheSampleCountAreExact()
    {
        var random = new Random(97);
        var operation = MathBlockCatalog.Standard.Get(Source);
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
            for (var row = width - 1; row < series.Length; row++)
            {
                var window = series.AsSpan(row - width + 1, width).ToArray();
                var exact = Exact(window);
                var alone = operation.Evaluate([MathBlockValue.Vector(window)]).AsScalar();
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
        var operation = MathBlockCatalog.Standard.Get(Source);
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
            var largest = 0.0;
            var sum = 0.0;
            for (var start = 0; start < Windows; start++)
            {
                var window = series.AsSpan(start, width).ToArray();
                double spread = (double)window.Max() - window.Min();
                var error = spread > 0 ? Math.Abs((double)values[start + width - 1] - Exact(window)) / spread : 0.0;
                largest = Math.Max(largest, error);
                sum += error;
            }

            lines.Add($"{kind} w={width}: largest {largest:G3}, mean {sum / Windows:G3} of the window's spread");
            within &= largest <= LargestError + 1e-6;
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
        var largest = 0.0;
        for (var window = 0; window < 500; window++)
        {
            // Shares 0.27 to 0.32 and 0.69 to 0.73.
            var share = window % 2 == 0 ? 0.27 + (0.05 * random.NextDouble()) : 0.69 + (0.04 * random.NextDouble());
            var ones = (int)Math.Round(share * width);
            var values = new float[width];
            for (var index = 0; index < width; index++)
                values[index] = (0.01f * random.NextSingle()) + (index < ones ? 1f : 0f);
            random.Shuffle(values);
            double spread = (double)values.Max() - values.Min();
            largest = Math.Max(largest, Math.Abs((double)Run(values, width)[width - 1] - Exact(values)) / spread);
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

    private static float[] Run(float[] series, int width) => Form(Source).Evaluate(
        [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]).AsVector().ToArray();

    // The median of all pair averages (v[i] + v[j]) / 2 with i <= j.
    private static float Exact(float[] window)
    {
        var averages = new float[window.Length * (window.Length + 1) / 2];
        var at = 0;
        for (var left = 0; left < window.Length; left++)
            for (var right = left; right < window.Length; right++)
                averages[at++] = (window[left] + window[right]) / 2f;
        Array.Sort(averages);
        var middle = averages.Length / 2;
        if ((averages.Length & 1) != 0)
            return averages[middle];
        var sum = averages[middle - 1] + averages[middle];
        return float.IsFinite(sum) ? sum * 0.5f : (averages[middle - 1] * 0.5f) + (averages[middle] * 0.5f);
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
}
