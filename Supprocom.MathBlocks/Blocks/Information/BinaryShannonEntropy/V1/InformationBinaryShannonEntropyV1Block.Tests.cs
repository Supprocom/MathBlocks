namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>information.binary-shannon-entropy@1</c> operation contract.</summary>
public sealed class InformationBinaryShannonEntropyV1BlockTests
{
    /// <summary>Checks the <c>information.binary-shannon-entropy@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("information.binary-shannon-entropy@1");

    /// <summary>Checks the <c>information.binary-shannon-entropy@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("information.binary-shannon-entropy@1");
}
