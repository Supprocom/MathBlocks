namespace Supprocom.MathBlocks.Tests;

public sealed class InformationConditionalMutualInformationV1BlockTests
{
    [Fact]
    [Trait("Category", "BlockContract")]
    public void Contract_is_valid() => MathBlockFeatureContractAssertions.Verify("information.conditional-mutual-information@1");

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
        var actual = double.NaN;
        var thread = new Thread(() => actual = MathBlockProbability.ConditionalMutualInformation([], firstCount, secondCount, 0)) { IsBackground = true };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(10)), "The call did not return.");
        Assert.Equal(0L, BitConverter.DoubleToInt64Bits(actual));
    }
}
