namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the cases of <c>combinatorics.factorial@1</c> that go beyond the shared operation contract.</summary>
public sealed class CombinatoricsFactorialV1BlockTests
{
    private static readonly MathBlockOperation Operation = MathBlockCatalog.Standard.Get("combinatorics.factorial", 1);

    /// <summary>Checks that every supported value from 0 to 34 has the bits of the product of all the integers up to it, and values outside that range are invalid.</summary>
    [Fact]
    [Trait("Category", "CostGuard")]
    public void ValuesMatchTheProductOverEveryFactor()
    {
        for (var value = -3; value <= 200; value++)
        {
            var actual = Operation.Evaluate([MathBlockValue.Scalar(value)]);
            if (value is >= 0 and <= 34)
            {
                Assert.True(actual.IsValid);
                Assert.Equal(
                    BitConverter.SingleToInt32Bits(ProductOverEveryFactor(value)),
                    BitConverter.SingleToInt32Bits(actual.AsScalar()));
            }
            else
            {
                Assert.False(actual.IsValid);
            }
        }
    }

    /// <summary>
    /// Checks that the largest values return invalid quickly. The call runs on a background thread so that the test ends if the call does not.
    /// </summary>
    [Theory]
    [InlineData(int.MaxValue)]
    [InlineData(int.MaxValue - 1)]
    [Trait("Category", "CostGuard")]
    public void TheLargestValuesReturnInfinity(int value)
    {
        var actual = MathBlockValue.Scalar(0f);
        var thread = new Thread(() => actual = Operation.Evaluate([MathBlockValue.Scalar(value)])) { IsBackground = true };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(10)), $"Factorial({value}) did not return.");
        Assert.False(actual.IsValid);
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
