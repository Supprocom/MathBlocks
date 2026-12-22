namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>scalar.hyperbolic-cosine@1</c> operation contract.</summary>
public sealed class ScalarHyperbolicCosineV1BlockTests
{
    /// <summary>Checks the <c>scalar.hyperbolic-cosine@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("scalar.hyperbolic-cosine@1");

    /// <summary>Checks the <c>scalar.hyperbolic-cosine@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("scalar.hyperbolic-cosine@1");
}
