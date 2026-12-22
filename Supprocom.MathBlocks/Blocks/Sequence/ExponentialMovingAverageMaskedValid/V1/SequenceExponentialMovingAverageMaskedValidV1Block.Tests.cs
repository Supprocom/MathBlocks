namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>sequence.exponential-moving-average-masked-valid@1</c> operation contract.</summary>
public sealed class SequenceExponentialMovingAverageMaskedValidV1BlockTests
{
    /// <summary>Checks the <c>sequence.exponential-moving-average-masked-valid@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("sequence.exponential-moving-average-masked-valid@1");

    /// <summary>Checks the <c>sequence.exponential-moving-average-masked-valid@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("sequence.exponential-moving-average-masked-valid@1");
}
