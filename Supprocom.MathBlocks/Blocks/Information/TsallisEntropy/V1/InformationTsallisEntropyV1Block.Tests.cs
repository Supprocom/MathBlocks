namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>information.tsallis-entropy@1</c> operation contract.</summary>
public sealed class InformationTsallisEntropyV1BlockTests
{
    /// <summary>Checks the <c>information.tsallis-entropy@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("information.tsallis-entropy@1");

    /// <summary>Checks the <c>information.tsallis-entropy@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("information.tsallis-entropy@1");
}
