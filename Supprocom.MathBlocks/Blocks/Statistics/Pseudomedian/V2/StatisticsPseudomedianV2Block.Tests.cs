namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>statistics.pseudomedian@2</c> operation contract.</summary>
public sealed class StatisticsPseudomedianV2BlockTests
{
    /// <summary>Checks the <c>statistics.pseudomedian@2</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("statistics.pseudomedian@2");

    /// <summary>Checks the <c>statistics.pseudomedian@2</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("statistics.pseudomedian@2");
}
