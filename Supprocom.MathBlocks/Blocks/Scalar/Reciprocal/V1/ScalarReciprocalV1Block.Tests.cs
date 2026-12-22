namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>scalar.reciprocal@1</c> operation contract.</summary>
public sealed class ScalarReciprocalV1BlockTests
{
    /// <summary>Checks the <c>scalar.reciprocal@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("scalar.reciprocal@1");

    /// <summary>Checks the <c>scalar.reciprocal@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("scalar.reciprocal@1");
}
