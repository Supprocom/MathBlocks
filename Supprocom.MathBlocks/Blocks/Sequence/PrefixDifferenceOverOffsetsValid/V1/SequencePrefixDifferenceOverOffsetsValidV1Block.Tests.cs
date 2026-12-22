namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>sequence.prefix-difference-over-offsets-valid@1</c> operation contract.</summary>
public sealed class SequencePrefixDifferenceOverOffsetsValidV1BlockTests
{
    /// <summary>Checks the <c>sequence.prefix-difference-over-offsets-valid@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("sequence.prefix-difference-over-offsets-valid@1");

    /// <summary>Checks the <c>sequence.prefix-difference-over-offsets-valid@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("sequence.prefix-difference-over-offsets-valid@1");
}
