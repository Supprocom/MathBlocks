namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>combinatorics.factorial@1</c> operation contract.</summary>
public sealed class CombinatoricsFactorialV1BlockTests
{
    /// <summary>Checks the <c>combinatorics.factorial@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("combinatorics.factorial@1");

    /// <summary>Checks the <c>combinatorics.factorial@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("combinatorics.factorial@1");

    /// <summary>Checks that every value from -3 to 200 has the bits of the product of all the integers up to it.</summary>
    [Fact]
    [Trait("Category", "CostGuard")]
    public void ValuesMatchTheProductOverEveryFactor()
    {
        for (var value = -3; value <= 200; value++)
            Assert.Equal(
                BitConverter.SingleToInt32Bits(ProductOverEveryFactor(value)),
                BitConverter.SingleToInt32Bits(MathBlockProbability.Factorial(value)));
    }

    /// <summary>
    /// Checks that the largest values return +infinity. The call runs on a background thread so that the test ends if the call does not.
    /// </summary>
    [Theory]
    [InlineData(int.MaxValue)]
    [InlineData(int.MaxValue - 1)]
    [Trait("Category", "CostGuard")]
    public void TheLargestValuesReturnInfinity(int value)
    {
        var actual = float.NaN;
        var thread = new Thread(() => actual = MathBlockProbability.Factorial(value)) { IsBackground = true };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(10)), $"Factorial({value}) did not return.");
        Assert.True(float.IsPositiveInfinity(actual));
    }

    // The product of every integer from 2 to the value, as Factorial computed it. Used only for small values.
    private static float ProductOverEveryFactor(int value)
    {
        var result = 1f;
        for (var index = 2; index <= value; index++)
            result *= index;
        return result;
    }
}
