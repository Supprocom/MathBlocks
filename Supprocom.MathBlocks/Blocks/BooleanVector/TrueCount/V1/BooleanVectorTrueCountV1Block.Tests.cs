namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>boolean-vector.true-count@1</c> operation contract.</summary>
public sealed class BooleanVectorTrueCountV1BlockTests
{
    /// <summary>Checks the <c>boolean-vector.true-count@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("boolean-vector.true-count@1");

    /// <summary>Checks the <c>boolean-vector.true-count@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("boolean-vector.true-count@1");
}
