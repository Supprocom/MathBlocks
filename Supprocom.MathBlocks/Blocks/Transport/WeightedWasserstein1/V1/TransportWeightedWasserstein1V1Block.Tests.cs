namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>transport.weighted-wasserstein-1@1</c> operation contract.</summary>
public sealed class TransportWeightedWasserstein1V1BlockTests
{
    /// <summary>Checks the <c>transport.weighted-wasserstein-1@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("transport.weighted-wasserstein-1@1");

    /// <summary>Checks the <c>transport.weighted-wasserstein-1@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("transport.weighted-wasserstein-1@1");
}
