namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>combinatorics.nonempty-subset-sums@1</c> operation contract.</summary>
public sealed class CombinatoricsNonemptySubsetSumsV1BlockTests
{
    /// <summary>Checks the <c>combinatorics.nonempty-subset-sums@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("combinatorics.nonempty-subset-sums@1");

    /// <summary>Checks the <c>combinatorics.nonempty-subset-sums@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("combinatorics.nonempty-subset-sums@1");
}
