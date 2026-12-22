namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>vector.cumulative-sum-masked-valid@1</c> operation contract.</summary>
public sealed class VectorCumulativeSumMaskedValidV1BlockTests
{
    /// <summary>Checks the <c>vector.cumulative-sum-masked-valid@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("vector.cumulative-sum-masked-valid@1");

    /// <summary>Checks the <c>vector.cumulative-sum-masked-valid@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("vector.cumulative-sum-masked-valid@1");
}
