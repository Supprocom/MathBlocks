namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>matrix.determinant@1</c> operation contract.</summary>
public sealed class MatrixDeterminantV1BlockTests
{
    /// <summary>Checks the <c>matrix.determinant@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("matrix.determinant@1");

    /// <summary>Checks the <c>matrix.determinant@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("matrix.determinant@1");
}
