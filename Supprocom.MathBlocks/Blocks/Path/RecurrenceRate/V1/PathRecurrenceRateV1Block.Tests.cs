namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>path.recurrence-rate@1</c> operation contract.</summary>
public sealed class PathRecurrenceRateV1BlockTests
{
    /// <summary>Checks the <c>path.recurrence-rate@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("path.recurrence-rate@1");

    /// <summary>Checks the <c>path.recurrence-rate@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("path.recurrence-rate@1");
}
