namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>order.isotonic-regression@1</c> operation contract.</summary>
public sealed class OrderIsotonicRegressionV1BlockTests
{
    /// <summary>Checks the <c>order.isotonic-regression@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("order.isotonic-regression@1");

    /// <summary>Checks the <c>order.isotonic-regression@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("order.isotonic-regression@1");
}
