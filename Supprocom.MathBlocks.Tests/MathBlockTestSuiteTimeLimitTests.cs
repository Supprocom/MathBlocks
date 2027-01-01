namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that the test assembly registers the hard 30-minute test suite time-limit framework.</summary>
public sealed class MathBlockTestSuiteTimeLimitTests
{
    /// <summary>Verifies the assembly registers <see cref="MathBlockTestSuiteTimeLimitFramework"/> as its xUnit test framework.</summary>
    [Fact]
    public void AssemblyRegistersTimeLimitTestFramework()
    {
        var attribute = Assert.Single(
            typeof(MathBlockTestSuiteTimeLimitTests).Assembly.GetCustomAttributesData(),
            data => data.AttributeType == typeof(TestFrameworkAttribute));

        Assert.Equal(2, attribute.ConstructorArguments.Count);
        Assert.Equal(
            typeof(MathBlockTestSuiteTimeLimitFramework).FullName,
            Assert.IsType<string>(attribute.ConstructorArguments[0].Value));
        Assert.Equal(
            "Supprocom.MathBlocks.Tests",
            Assert.IsType<string>(attribute.ConstructorArguments[1].Value));
    }

    /// <summary>Verifies the hardcoded suite time limit is exactly 30 minutes.</summary>
    [Fact]
    public void HardTimeLimitIsThirtyMinutes()
    {
        Assert.Equal(30, MathBlockTestSuiteTimeLimitFramework.MaximumDurationMinutes);
        Assert.Equal(TimeSpan.FromMinutes(30), MathBlockTestSuiteTimeLimitFramework.MaximumDuration);
    }

    /// <summary>Verifies a finished run gets its line only above 15 minutes, and that the line gives its length.</summary>
    [Fact]
    public void OnlyARunAboveFifteenMinutesIsNoted()
    {
        Assert.Null(MathBlockTestSuiteTimeLimitFramework.SlowRunNote(TimeSpan.FromMinutes(15)));
        Assert.Contains("took 15.5 minutes", MathBlockTestSuiteTimeLimitFramework.SlowRunNote(TimeSpan.FromMinutes(15.5)), StringComparison.Ordinal);
    }
}
