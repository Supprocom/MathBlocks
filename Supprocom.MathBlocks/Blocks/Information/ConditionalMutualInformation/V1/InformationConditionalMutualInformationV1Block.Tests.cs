namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the cases of <c>information.conditional-mutual-information@1</c> that go beyond the shared operation contract.</summary>
public sealed class InformationConditionalMutualInformationV1BlockTests
{
    private static readonly MathBlockOperation Operation = MathBlockCatalog.Standard.Get("information.conditional-mutual-information", 1);

    /// <summary>
    /// Checks that no condition states return invalid quickly for any first and second counts. Each call runs on a background thread so that the test ends if the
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
        var actual = MathBlockValue.Scalar(0f);
        var thread = new Thread(() => actual = Operation.Evaluate([
            MathBlockValue.Vector(Array.Empty<float>()),
            MathBlockValue.Scalar(firstCount),
            MathBlockValue.Scalar(secondCount),
            MathBlockValue.Scalar(0f)]))
        {
            IsBackground = true
        };
        thread.Start();
        Assert.True(thread.Join(TimeSpan.FromSeconds(10)), $"({firstCount}, {secondCount}, 0) did not return.");
        Assert.False(actual.IsValid);
    }

    /// <summary>Checks that a missing list is refused before the counts are read.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void AMissingListIsRefused() =>
        Assert.Throws<ArgumentNullException>(() => Operation.Evaluate((IReadOnlyList<MathBlockValue>)null!));
}
