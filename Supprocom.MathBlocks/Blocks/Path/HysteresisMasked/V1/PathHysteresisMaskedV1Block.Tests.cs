namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>path.hysteresis-masked@1</c> operation contract.</summary>
public sealed class PathHysteresisMaskedV1BlockTests
{
    /// <summary>Checks the <c>path.hysteresis-masked@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("path.hysteresis-masked@1");

    /// <summary>Checks the <c>path.hysteresis-masked@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("path.hysteresis-masked@1");
}
