namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the bit comparisons with a direct calculation on series longer than the chunk, tile, sweep and merge-run widths.</summary>
public sealed class MathBlockWidthParityTests
{
    private const int Rows = 5_000;
    private const float Fill = -9f;

    // Small whole numbers, so every sum and every prefix is exact in Single and has one set of bits.
    private static float[] Series()
    {
        var random = new Random(20261223);
        return [.. Enumerable.Range(0, Rows).Select(_ => (float)random.Next(1, 8))];
    }

    private static int[] Bits(IEnumerable<float> values) => [.. values.Select(BitConverter.SingleToInt32Bits)];

    /// <summary>Verifies the rows over offsets equal the direct fold of each window.</summary>
    [Theory]
    [InlineData("sequence.sum-over-offsets", -3, 0)]
    [InlineData("sequence.sum-over-offsets", -16, 16)]
    [InlineData("sequence.sum-over-offsets", -1_100, 0)]
    [InlineData("sequence.sum-over-offsets", 0, 1_100)]
    [InlineData("sequence.maximum-over-offsets", -3, 0)]
    [InlineData("sequence.maximum-over-offsets", -16, 16)]
    [InlineData("sequence.maximum-over-offsets", -1_100, 0)]
    [InlineData("sequence.maximum-over-offsets", 0, 1_100)]
    [InlineData("sequence.prefix-difference-over-offsets", -3, 0)]
    [InlineData("sequence.prefix-difference-over-offsets", -1_100, 0)]
    [InlineData("sequence.prefix-difference-over-offsets", 0, 1_100)]
    public void RowsOverOffsetsEqualTheDirectFold(string identifier, int start, int end)
    {
        ArgumentException.ThrowIfNullOrEmpty(identifier);
        var series = Series();
        var available = Enumerable.Range(0, Rows).Select(row => row % 1_777 != 900).ToArray();
        var maximum = identifier.Contains("maximum", StringComparison.Ordinal);
        var expected = new float[Rows];
        for (var row = 0; row < Rows; row++)
        {
            expected[row] = Fill;
            if (row + start < 0 || row + end >= Rows)
                continue;
            var window = Enumerable.Range(row + start, end - start + 1).ToArray();
            if (window.All(index => available[index]))
                expected[row] = window.Aggregate(0f, (total, index) => maximum ? Math.Max(total, series[index]) : total + series[index]);
        }

        var result = MathBlockCatalog.Standard.Get(identifier).Evaluate(
            MathBlockValue.Vector(series),
            MathBlockValue.BooleanVector(available),
            MathBlockValue.Vector(Enumerable.Range(0, Rows).Select(row => (float)row)),
            MathBlockValue.Scalar(start),
            MathBlockValue.Scalar(end),
            MathBlockValue.Scalar(Fill));

        Assert.True(result.IsValid, result.InvalidReason);
        Assert.Equal(Bits(expected), Bits(result.AsVector().ToArray()));
    }

    /// <summary>Verifies sort and rank, with ties and both zeros, against a stable reference order.</summary>
    [Fact]
    public void SortAndRankEqualAStableReference()
    {
        var series = Series();
        series[10] = 0f;
        series[4_000] = -0f;
        series[4_500] = 0f;
        var sorted = series.Order().ToArray();
        var ranks = series.Select(value => (sorted.Count(other => other < value) + 1f + sorted.Count(other => other <= value)) / 2f);

        var sort = MathBlockCatalog.Standard.Get("vector.sort").Evaluate(MathBlockValue.Vector(series));
        var rank = MathBlockCatalog.Standard.Get("vector.rank").Evaluate(MathBlockValue.Vector(series));

        Assert.Equal(Bits(sorted), Bits(sort.AsVector().ToArray()));
        Assert.Equal(Bits(ranks), Bits(rank.AsVector().ToArray()));
    }
}
