namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>scalar.arc-tangent-2@1</c> operation contract.</summary>
public sealed class ScalarArcTangent2V1BlockTests
{
    /// <summary>Checks the <c>scalar.arc-tangent-2@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("scalar.arc-tangent-2@1");

    /// <summary>Checks the <c>scalar.arc-tangent-2@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("scalar.arc-tangent-2@1");
}
