namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>information.conditional-mutual-information@1</c> operation contract.</summary>
public sealed class InformationConditionalMutualInformationV1BlockTests
{
    /// <summary>Checks the <c>information.conditional-mutual-information@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("information.conditional-mutual-information@1");

    /// <summary>Checks the <c>information.conditional-mutual-information@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("information.conditional-mutual-information@1");

    /// <summary>
    /// Checks that no condition states give 0 for any first and second counts. Each call runs on a background thread so that the test ends if the
    /// call does not.
    /// </summary>
    [Theory]
    [InlineData(int.MaxValue, int.MaxValue)]
    [InlineData(2, 2)]
    [InlineData(0, 0)]
    [InlineData(-3, 5)]
    [InlineData(5, -3)]
    [InlineData(int.MinValue, int.MinValue)]
    [Trait("Category", "CostGuard")]
    public void NoConditionStatesGiveZero(int firstCount, int secondCount)
    {
        var actual = float.NaN;
        var thread = new Thread(() => actual = MathBlockProbability.ConditionalMutualInformation([], firstCount, secondCount, 0)) { IsBackground = true };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(10)), $"({firstCount}, {secondCount}, 0) did not return.");
        Assert.Equal(0, BitConverter.SingleToInt32Bits(actual));
    }

    /// <summary>Checks that a missing list is refused before the counts are read.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void AMissingListIsRefused() =>
        Assert.Throws<ArgumentNullException>(() => MathBlockProbability.ConditionalMutualInformation(null!, 2, 2, 0));
}
