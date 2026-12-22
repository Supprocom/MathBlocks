namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>extension.mcshane@1</c> operation contract.</summary>
public sealed class ExtensionMcshaneV1BlockTests
{
    /// <summary>Checks the <c>extension.mcshane@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("extension.mcshane@1");

    /// <summary>Checks the <c>extension.mcshane@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("extension.mcshane@1");
}
