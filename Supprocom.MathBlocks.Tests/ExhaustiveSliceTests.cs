namespace Supprocom.MathBlocks.Tests;

/// <summary>Proves that the slices of MB_EXHAUSTIVE_SLICE partition a chunk space and that the setting is parsed strictly.</summary>
public sealed class ExhaustiveSliceTests
{
    /// <summary>Every chunk lies in exactly one slice, and the slices are contiguous and in order.</summary>
    [Theory]
    [InlineData(1, 256)]
    [InlineData(2, 256)]
    [InlineData(7, 256)]
    [InlineData(8, 256)]
    [InlineData(16, 256)]
    [InlineData(3, 100)]
    [InlineData(7, 100)]
    [InlineData(64, 100)]
    [InlineData(300, 256)]
    [InlineData(5, 3)]
    [InlineData(1, 1)]
    [InlineData(4, 1)]
    [InlineData(9, 0)]
    public void SlicesAreADisjointCompletePartition(int count, int chunks)
    {
        var covered = new int[chunks];
        var expectedFirst = 0;
        for (var index = 0; index < count; index++)
        {
            var (first, end) = new ExhaustiveSlice(index, count).Chunks(chunks);
            Assert.Equal(expectedFirst, first);
            Assert.True(end >= first);
            for (var chunk = first; chunk < end; chunk++)
                covered[chunk]++;
            expectedFirst = end;
        }

        Assert.Equal(chunks, expectedFirst);
        Assert.All(covered, times => Assert.Equal(1, times));
    }

    /// <summary>Slices differ in size by at most one chunk.</summary>
    [Fact]
    public void SliceSizesAreBalanced()
    {
        foreach (var count in new[] { 3, 7, 16, 100 })
        {
            var smallest = int.MaxValue;
            var largest = 0;
            for (var index = 0; index < count; index++)
            {
                var (first, end) = new ExhaustiveSlice(index, count).Chunks(100);
                smallest = Math.Min(smallest, end - first);
                largest = Math.Max(largest, end - first);
            }

            Assert.True(largest - smallest <= 1);
        }
    }

    /// <summary>Unset or empty is the whole space.</summary>
    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("0/1")]
    public void UnsetIsTheWholeSpace(string? text)
    {
        var slice = ExhaustiveSlice.Parse(text);
        Assert.Equal((0, 256), slice.Chunks(256));
        Assert.Equal("slice 0/1", slice.ToString());
    }

    /// <summary>A well-formed value selects its slice.</summary>
    [Fact]
    public void ParsesKOverN()
    {
        var slice = ExhaustiveSlice.Parse("2/8");
        Assert.Equal(2, slice.Index);
        Assert.Equal(8, slice.Count);
        Assert.Equal((64, 96), slice.Chunks(256));
    }

    /// <summary>A malformed value, k at or above n, or n of zero fails instead of running nothing.</summary>
    [Theory]
    [InlineData("2")]
    [InlineData("/8")]
    [InlineData("2/")]
    [InlineData("a/b")]
    [InlineData("-1/4")]
    [InlineData("1/2/3")]
    [InlineData("1.5/4")]
    [InlineData(" 1/4")]
    [InlineData("8/8")]
    [InlineData("9/8")]
    [InlineData("0/0")]
    [InlineData("1/99999999999")]
    public void RejectsMalformedValues(string text) =>
        Assert.ThrowsAny<Exception>(() => ExhaustiveSlice.Parse(text));
}
