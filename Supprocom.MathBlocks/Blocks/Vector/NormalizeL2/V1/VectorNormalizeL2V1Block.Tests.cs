namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>vector.normalize-l2@1</c> operation contract.</summary>
public sealed class VectorNormalizeL2V1BlockTests
{
    /// <summary>Checks the <c>vector.normalize-l2@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("vector.normalize-l2@1");

    /// <summary>Checks the <c>vector.normalize-l2@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("vector.normalize-l2@1");
}
