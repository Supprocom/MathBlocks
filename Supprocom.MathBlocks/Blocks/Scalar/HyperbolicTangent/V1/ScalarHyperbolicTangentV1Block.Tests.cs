namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>scalar.hyperbolic-tangent@1</c> operation contract.</summary>
public sealed class ScalarHyperbolicTangentV1BlockTests
{
    /// <summary>Checks the <c>scalar.hyperbolic-tangent@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("scalar.hyperbolic-tangent@1");

    /// <summary>Checks the <c>scalar.hyperbolic-tangent@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("scalar.hyperbolic-tangent@1");
}
