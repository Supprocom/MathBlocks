using System.Diagnostics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>probability.poisson-cdf@1</c> operation contract.</summary>
public sealed class ProbabilityPoissonCdfV1BlockTests
{
    /// <summary>Checks the <c>probability.poisson-cdf@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("probability.poisson-cdf@1");

    /// <summary>
    /// Checks that long counts finish quickly, with the bits the released 0.6.0 summed over every term. The terms the
    /// sum skips are exactly 0.0 (their exponent is below -800), so the sum is unchanged.
    /// </summary>
    [Theory]
    [InlineData(110d, 4194304, 0x3FF0000000000168L)]
    [InlineData(1d, 100000, 0x3FF0000000000000L)]
    [InlineData(110d, 8192, 0x3FF0000000000168L)]
    [InlineData(110d, 0, 0x3603BF2CF6722E46L)]
    [InlineData(110d, 109, 0x3FDF3040DFBCB7F4L)]
    [InlineData(110d, 110, 0x3FE0CF7EC50DCF83L)]
    [InlineData(110d, 111, 0x3FE2040EFDCBD349L)]
    [InlineData(0.5d, 1, 0x3FED1D0C7AA76114L)]
    [InlineData(1e6d, 999999, 0x3FDFFDD23D2DBB72L)]
    [InlineData(1e6d, 1000000, 0x3FE0022DC313C605L)]
    [InlineData(1e6d, 100000, 0L)]
    [InlineData(1e300d, 4194304, 0L)]
    [InlineData(0d, 4194304, 0x3FF0000000000000L)]
    public void LongCountsMatchTheSumOverEveryTerm(double rate, int count, long expectedBits)
    {
        var watch = Stopwatch.StartNew();
        var actual = MathBlockAdvanced.PoissonCdf(rate, count);
        Assert.True(watch.Elapsed < TimeSpan.FromSeconds(1), $"PoissonCdf({rate}, {count}) took {watch.Elapsed.TotalMilliseconds} ms.");
        Assert.Equal(expectedBits, BitConverter.DoubleToInt64Bits(actual));
    }

    /// <summary>Checks that the sum has the bits of the sum over every term from 0 to the count.</summary>
    [Theory]
    [InlineData(0d)]
    [InlineData(double.Epsilon)]
    [InlineData(1e-300d)]
    [InlineData(0.5d)]
    [InlineData(1d)]
    [InlineData(2d)]
    [InlineData(10d)]
    [InlineData(109.5d)]
    [InlineData(745d)]
    [InlineData(800d)]
    [InlineData(1000d)]
    [InlineData(100000d)]
    [Trait("Category", "CostGuard")]
    public void SumsMatchTheSumOverEveryTerm(double rate)
    {
        foreach (var count in new[] { -3, -1, 0, 1, 2, 10, 100, 171, 200, 745, 1000, 5000, 99000, 100000, 101000, 120000 })
        {
            if (rate == 0d && count < 0)
                continue;
            var expected = 0d;
            for (var index = 0; index <= count; index++)
                expected += MathBlockAdvanced.PoissonPmf(rate, index);
            Assert.Equal(BitConverter.DoubleToInt64Bits(expected), BitConverter.DoubleToInt64Bits(MathBlockAdvanced.PoissonCdf(rate, count)));
        }
    }

    /// <summary>
    /// Checks that the sum returns at the largest count, with a small rate and with a rate above every index. The call runs on a background
    /// thread so that the test ends if the call does not.
    /// </summary>
    [Theory]
    [InlineData(2d)]
    [InlineData(2147483648d)]
    [Trait("Category", "CostGuard")]
    public void TheSumReturnsAtTheLargestCount(double rate)
    {
        var actual = double.NaN;
        var thread = new Thread(() => actual = MathBlockAdvanced.PoissonCdf(rate, int.MaxValue)) { IsBackground = true };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(60)), "The call did not return.");
        if (rate < 1000d)
            Assert.Equal(BitConverter.DoubleToInt64Bits(MathBlockAdvanced.PoissonCdf(rate, 1000)), BitConverter.DoubleToInt64Bits(actual));
        else
            Assert.InRange(actual, 0.4d, 0.6d);
    }

    /// <summary>Checks that a rate that is negative or not finite gives NaN at the largest count.</summary>
    [Theory]
    [InlineData(-1d)]
    [InlineData(double.NegativeInfinity)]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NaN)]
    [Trait("Category", "CostGuard")]
    public void OtherRatesGiveNaN(double rate)
    {
        var actual = 0d;
        var thread = new Thread(() => actual = MathBlockAdvanced.PoissonCdf(rate, int.MaxValue)) { IsBackground = true };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(10)), "The call did not return.");
        Assert.True(double.IsNaN(actual));
    }
}
