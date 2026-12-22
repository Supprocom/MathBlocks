namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>vector.quantile@1</c> operation contract.</summary>
public sealed class VectorQuantileV1BlockTests
{
    /// <summary>Checks the <c>vector.quantile@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("vector.quantile@1");

    /// <summary>Checks the <c>vector.quantile@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("vector.quantile@1");
}
