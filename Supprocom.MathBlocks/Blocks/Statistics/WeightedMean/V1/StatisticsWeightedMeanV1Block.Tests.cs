namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>statistics.weighted-mean@1</c> operation contract.</summary>
public sealed class StatisticsWeightedMeanV1BlockTests
{
    /// <summary>Checks the <c>statistics.weighted-mean@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("statistics.weighted-mean@1");

    /// <summary>Checks the <c>statistics.weighted-mean@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("statistics.weighted-mean@1");
}
