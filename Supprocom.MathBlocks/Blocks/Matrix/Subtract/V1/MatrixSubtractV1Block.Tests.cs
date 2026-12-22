namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>matrix.subtract@1</c> operation contract.</summary>
public sealed class MatrixSubtractV1BlockTests
{
    /// <summary>Checks the <c>matrix.subtract@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("matrix.subtract@1");

    /// <summary>Checks the <c>matrix.subtract@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("matrix.subtract@1");
}
