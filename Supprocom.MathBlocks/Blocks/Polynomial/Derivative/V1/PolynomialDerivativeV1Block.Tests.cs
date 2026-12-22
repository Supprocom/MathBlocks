namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>polynomial.derivative@1</c> operation contract.</summary>
public sealed class PolynomialDerivativeV1BlockTests
{
    /// <summary>Checks the <c>polynomial.derivative@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("polynomial.derivative@1");

    /// <summary>Checks the <c>polynomial.derivative@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("polynomial.derivative@1");
}
