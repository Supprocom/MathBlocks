namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>polynomial.cubic-roots@1</c> operation contract.</summary>
public sealed class PolynomialCubicRootsV1BlockTests
{
    /// <summary>Checks the <c>polynomial.cubic-roots@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("polynomial.cubic-roots@1");

    /// <summary>Checks the <c>polynomial.cubic-roots@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("polynomial.cubic-roots@1");
}
