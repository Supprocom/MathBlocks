namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>survival.product-limit@1</c> operation contract.</summary>
public sealed class SurvivalProductLimitV1BlockTests
{
    /// <summary>Checks the <c>survival.product-limit@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("survival.product-limit@1");

    /// <summary>Checks the <c>survival.product-limit@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("survival.product-limit@1");
}
