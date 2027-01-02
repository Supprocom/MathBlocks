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
        var unavailablePrefix = new int[Rows + 1];
        for (var row = 0; row < Rows; row++)
            unavailablePrefix[row + 1] = unavailablePrefix[row] + (available[row] ? 0 : 1);

        var expected = new float[Rows];
        Array.Fill(expected, Fill);
        if (maximum)
        {
            var deque = new int[Rows];
            var head = 0;
            var tail = 0;
            var pushedEnd = -1;
            for (var row = 0; row < Rows; row++)
            {
                var windowStart = row + start;
                var windowEnd = row + end;
                if (windowStart < 0 || windowEnd >= Rows)
                    continue;
                while (pushedEnd < windowEnd)
                {
                    pushedEnd++;
                    var candidate = series[pushedEnd];
                    while (tail > head && series[deque[tail - 1]] <= candidate)
                        tail--;
                    deque[tail++] = pushedEnd;
                }

                while (head < tail && deque[head] < windowStart)
                    head++;
                if (unavailablePrefix[windowEnd + 1] == unavailablePrefix[windowStart])
                    expected[row] = series[deque[head]];
            }
        }
        else
        {
            var prefixSum = new float[Rows + 1];
            for (var row = 0; row < Rows; row++)
                prefixSum[row + 1] = prefixSum[row] + series[row];
            for (var row = 0; row < Rows; row++)
            {
                var windowStart = row + start;
                var windowEnd = row + end;
                if (windowStart < 0 || windowEnd >= Rows)
                    continue;
                if (unavailablePrefix[windowEnd + 1] == unavailablePrefix[windowStart])
                    expected[row] = prefixSum[windowEnd + 1] - prefixSum[windowStart];
            }
        }

        var result = MathBlockCatalog.Standard.Get(identifier).Evaluate([
            MathBlockValue.Vector(series),
            MathBlockValue.BooleanVector(available),
            MathBlockValue.Vector(Enumerable.Range(0, Rows).Select(row => (float)row)),
            MathBlockValue.Scalar(start),
            MathBlockValue.Scalar(end),
            MathBlockValue.Scalar(Fill)]);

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
        var ranks = new float[series.Length];
        for (var index = 0; index < series.Length; index++)
        {
            var value = series[index];
            var lo = 0;
            var hi = sorted.Length;
            while (lo < hi)
            {
                var mid = lo + ((hi - lo) / 2);
                if (sorted[mid] < value)
                    lo = mid + 1;
                else
                    hi = mid;
            }

            var less = lo;
            hi = sorted.Length;
            while (lo < hi)
            {
                var mid = lo + ((hi - lo) / 2);
                if (sorted[mid] <= value)
                    lo = mid + 1;
                else
                    hi = mid;
            }

            ranks[index] = (less + 1f + lo) / 2f;
        }

        var sort = MathBlockCatalog.Standard.Get("vector.sort").Evaluate([MathBlockValue.Vector(series)]);
        var rank = MathBlockCatalog.Standard.Get("vector.rank").Evaluate([MathBlockValue.Vector(series)]);

        Assert.Equal(Bits(sorted), Bits(sort.AsVector().ToArray()));
        Assert.Equal(Bits(ranks), Bits(rank.AsVector().ToArray()));
    }
}
