namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>boolean.and@1</c> operation contract.</summary>
public sealed class BooleanAndV1BlockTests
{
    /// <summary>Checks the <c>boolean.and@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("boolean.and@1");

    /// <summary>Checks the <c>boolean.and@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("boolean.and@1");
}
