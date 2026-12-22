namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>vector.l1-norm@1</c> operation contract.</summary>
public sealed class VectorL1NormV1BlockTests
{
    /// <summary>Checks the <c>vector.l1-norm@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("vector.l1-norm@1");

    /// <summary>Checks the <c>vector.l1-norm@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("vector.l1-norm@1");
}
