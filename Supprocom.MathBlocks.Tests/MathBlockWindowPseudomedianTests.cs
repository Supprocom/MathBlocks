using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.pseudomedian finds the median of the pair averages by counting with at most three walks, an
/// approximation where the wanted rank is not beside a trial value. This bounds its error against the source on each window.
/// </summary>
public sealed class MathBlockWindowPseudomedianTests(ITestOutputHelper output)
{
    private const string Source = "statistics.pseudomedian";

    /// <summary>Up to width 12 the walks reach every pair, so the form has the values of its source.</summary>
    [Fact]
    public void RowsUpToWidthTwelveAreExact()
    {
        var random = new Random(97);
        var operation = MathBlockCatalog.Standard.Get(Source);
        for (var width = 1; width <= 12; width++)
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
            var values = Form(Source).Evaluate(
                [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]).AsVector();
            for (var row = width - 1; row < series.Length; row++)
            {
                var window = series.AsSpan(row - width + 1, width);
                var exact = operation.Evaluate([MathBlockValue.Vector(window.ToArray())]);
                var fastExact = ExactPairAverageMedian(window);
                Assert.Equal(BitConverter.SingleToInt32Bits(exact.AsScalar()), BitConverter.SingleToInt32Bits(fastExact));
                Assert.True(exact.AsScalar() == values[row], $"w={width} row {row}: {values[row]:G9}, exact {exact.AsScalar():G9}.");
            }
        }
    }

    /// <summary>The root mean square error is at most a tenth of the statistic's own spread from window to window.</summary>
    [Theory]
    [InlineData("noise")]
    [InlineData("trend")]
    [InlineData("walk")]
    [InlineData("cauchy")]
    [InlineData("ties")]
    public void ErrorIsBelowATenthOfTheSpread(string kind)
    {
        const int Windows = 3_000;
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256 })
        {
            var rows = Windows + width - 1;
            var random = new Random(41 + width);
            var walk = 100.0;
            var series = new float[rows];
            for (var row = 0; row < rows; row++)
            {
                var normal = Math.Sqrt(-2 * Math.Log(1 - random.NextDouble())) * Math.Cos(2 * Math.PI * random.NextDouble());
                walk += normal;
                series[row] = kind switch
                {
                    "noise" => (float)normal,
                    "trend" => (float)((0.5 * row) + (3 * normal)),
                    "walk" => (float)walk,
                    "cauchy" => (float)Math.Tan(Math.PI * (random.NextDouble() - 0.5)),
                    _ => random.Next(5)
                };
            }

            var values = Form(Source).Evaluate(
                [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]).AsVector();
            var exact = new double[Windows];
            var square = 0.0;
            var scratch = new float[width];
            for (var start = 0; start < Windows; start++)
            {
                exact[start] = ExactPairAverageMedian(series.AsSpan(start, width), scratch);
                var error = values[start + width - 1] - exact[start];
                square += error * error;
            }

            var mean = exact.Average();
            var spread = Math.Sqrt(exact.Average(value => (value - mean) * (value - mean)));
            var rootMeanSquare = Math.Sqrt(square / Windows);
            Assert.True(rootMeanSquare <= 0.1 * spread, $"{kind} w={width}: error {rootMeanSquare:G3}, spread {spread:G3}.");
        }
    }

    /// <summary>
    /// The number for the release notes: the largest absolute error over the statistic's spread from window to window, per
    /// kind of data and width, written to the test output.
    /// </summary>
    [Theory]
    [InlineData("noise")]
    [InlineData("trend")]
    [InlineData("walk")]
    [InlineData("cauchy")]
    [InlineData("ties")]
    public void LargestErrorIsBelowTheSpread(string kind)
    {
        const int Windows = 20_000;
        var worst = new List<string>();
        var within = true;
        foreach (var width in new[] { 13, 24, 48, 64, 89, 256 })
        {
            var random = new Random(41 + width);
            var walk = 100.0;
            var series = new float[Windows + width - 1];
            for (var row = 0; row < series.Length; row++)
            {
                var normal = Math.Sqrt(-2 * Math.Log(1 - random.NextDouble())) * Math.Cos(2 * Math.PI * random.NextDouble());
                walk += normal;
                series[row] = kind switch
                {
                    "noise" => (float)normal,
                    "trend" => (float)((0.5 * row) + (3 * normal)),
                    "walk" => (float)walk,
                    "cauchy" => (float)Math.Tan(Math.PI * (random.NextDouble() - 0.5)),
                    _ => random.Next(5)
                };
            }

            var values = Form(Source).Evaluate(
                [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]).AsVector();
            var exact = new double[Windows];
            var largest = 0.0;
            var scratch = new float[width];
            for (var start = 0; start < Windows; start++)
            {
                exact[start] = ExactPairAverageMedian(series.AsSpan(start, width), scratch);
                largest = Math.Max(largest, Math.Abs(values[start + width - 1] - exact[start]));
            }

            var mean = exact.Average();
            var spread = Math.Sqrt(exact.Average(value => (value - mean) * (value - mean)));
            // Data with no spread has no ratio: the error itself is held to the spread.
            var ratio = spread != 0 ? $", ratio {largest / spread:G3}" : "";
            worst.Add($"{kind} w={width}: largest error {largest:G3}, spread {spread:G3}{ratio}");
            within &= largest <= spread;
        }

        var lines = string.Join(Environment.NewLine, worst);
        output.WriteLine(lines);
        Assert.True(within, lines);
    }

    private static float ExactPairAverageMedian(ReadOnlySpan<float> values, float[]? scratch = null)
    {
        var count = values.Length;
        if (count == 1)
            return (values[0] + values[0]) * 0.5f;

        var sorted = scratch is not null && scratch.Length >= count ? scratch : new float[count];
        values.CopyTo(sorted);
        Array.Sort(sorted, 0, count);

        var totalPairs = ((long)count * (count + 1)) >> 1;
        var lowerRank = (totalPairs - 1) >> 1;
        var upperRank = totalPairs >> 1;

        var minKey = MagnitudeOrderKey((sorted[0] + sorted[0]) * 0.5f);
        var maxKey = MagnitudeOrderKey((sorted[count - 1] + sorted[count - 1]) * 0.5f);
        var lower = SelectPairAverageByRank(sorted, count, lowerRank, minKey, maxKey);
        var upper = lowerRank == upperRank ? lower : SelectPairAverageByRank(sorted, count, upperRank, MagnitudeOrderKey(lower), maxKey);
        if (lower == 0f && upper == 0f)
            return ResolveSignedZero(values, sorted, count, lowerRank, upperRank);
        var sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }

    private static float SelectPairAverageByRank(float[] sorted, int count, long targetRank, uint low, uint high)
    {
        while (low < high)
        {
            var mid = low + ((high - low) >> 1);
            var threshold = FromMagnitudeOrderKey(mid);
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

            _ = threshold;
            if (notAbove <= targetRank)
                low = mid + 1u;
            else
                high = mid;
        }

        return FromMagnitudeOrderKey(low);
    }

    private static float ResolveSignedZero(ReadOnlySpan<float> original, float[] sorted, int count, long lowerRank, long upperRank)
    {
        long strictlyNegative = 0;
        var right = count - 1;
        for (var left = 0; left < count; left++)
        {
            var first = sorted[left];
            while (right >= left && (first + sorted[right]) * 0.5f >= 0f)
                right--;
            if (right >= left)
                strictlyNegative += right - left + 1;
        }

        var lowerOffset = lowerRank - strictlyNegative;
        var upperOffset = upperRank - strictlyNegative;
        var zeros = new List<float>();
        for (var left = 0; left < count; left++)
        {
            for (var r = left; r < count; r++)
            {
                var avg = (original[left] + original[r]) * 0.5f;
                if (avg == 0f)
                    zeros.Add(avg);
            }
        }

        zeros.Sort(static (a, b) => MathBlockBits32.TotalOrderKey(a).CompareTo(MathBlockBits32.TotalOrderKey(b)));
        var lo = zeros[(int)lowerOffset];
        var hi = zeros[(int)upperOffset];
        return (lo + hi) * 0.5f;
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
