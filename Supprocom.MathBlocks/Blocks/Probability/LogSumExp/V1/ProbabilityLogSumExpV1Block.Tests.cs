namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>probability.log-sum-exp@1</c> operation contract.</summary>
public sealed class ProbabilityLogSumExpV1BlockTests
{
    /// <summary>Checks the <c>probability.log-sum-exp@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("probability.log-sum-exp@1");

    /// <summary>Checks the <c>probability.log-sum-exp@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("probability.log-sum-exp@1");
}
