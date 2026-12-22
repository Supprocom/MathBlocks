namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>capacity.choquet-integral@1</c> operation contract.</summary>
public sealed class CapacityChoquetIntegralV1BlockTests
{
    /// <summary>Checks the <c>capacity.choquet-integral@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("capacity.choquet-integral@1");

    /// <summary>Checks the <c>capacity.choquet-integral@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("capacity.choquet-integral@1");
}
