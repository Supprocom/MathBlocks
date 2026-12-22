namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>path.longest-true-run@1</c> operation contract.</summary>
public sealed class PathLongestTrueRunV1BlockTests
{
    /// <summary>Checks the <c>path.longest-true-run@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("path.longest-true-run@1");

    /// <summary>Checks the <c>path.longest-true-run@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("path.longest-true-run@1");
}
