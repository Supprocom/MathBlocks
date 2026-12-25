namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>combinatorics.factorial@1</c> operation contract.</summary>
public sealed class CombinatoricsFactorialV1BlockTests
{
    /// <summary>Checks the <c>combinatorics.factorial@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("combinatorics.factorial@1");

    /// <summary>Checks that every value from -3 to 200 has the bits of the product over every term.</summary>
    [Fact]
    [Trait("Category", "CostGuard")]
    public void ValuesMatchTheProductOverEveryFactor()
    {
        for (var value = -3; value <= 200; value++)
        {
            var expected = 1d;
            for (var index = 2; index <= value; index++)
                expected *= index;
            Assert.Equal(BitConverter.DoubleToInt64Bits(expected), BitConverter.DoubleToInt64Bits(MathBlockProbability.Factorial(value)));
        }

        Assert.True(double.IsFinite(MathBlockProbability.Factorial(170)));
        Assert.True(double.IsPositiveInfinity(MathBlockProbability.Factorial(171)));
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
        var actual = double.NaN;
        var thread = new Thread(() => actual = MathBlockProbability.Factorial(value)) { IsBackground = true };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(10)), "The call did not return.");
        Assert.True(double.IsPositiveInfinity(actual));
    }
}
