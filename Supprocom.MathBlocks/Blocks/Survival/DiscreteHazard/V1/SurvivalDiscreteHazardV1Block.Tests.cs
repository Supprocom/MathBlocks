namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>survival.discrete-hazard@1</c> operation contract.</summary>
public sealed class SurvivalDiscreteHazardV1BlockTests
{
    /// <summary>Checks the <c>survival.discrete-hazard@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("survival.discrete-hazard@1");

    /// <summary>Checks the <c>survival.discrete-hazard@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("survival.discrete-hazard@1");
}
