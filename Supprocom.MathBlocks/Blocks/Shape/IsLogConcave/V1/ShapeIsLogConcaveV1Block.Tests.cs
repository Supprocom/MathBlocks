namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>shape.is-log-concave@1</c> operation contract.</summary>
public sealed class ShapeIsLogConcaveV1BlockTests
{
    /// <summary>Checks the <c>shape.is-log-concave@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("shape.is-log-concave@1");

    /// <summary>Checks the <c>shape.is-log-concave@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("shape.is-log-concave@1");
}
