namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>boolean-vector.any@1</c> operation contract.</summary>
public sealed class BooleanVectorAnyV1BlockTests
{
    /// <summary>Checks the <c>boolean-vector.any@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("boolean-vector.any@1");

    /// <summary>Checks the <c>boolean-vector.any@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("boolean-vector.any@1");
}
