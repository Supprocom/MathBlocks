namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>scalar.minimum@1</c> operation contract.</summary>
public sealed class ScalarMinimumV1BlockTests
{
    /// <summary>Checks the <c>scalar.minimum@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("scalar.minimum@1");

    /// <summary>Checks the <c>scalar.minimum@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("scalar.minimum@1");
}
