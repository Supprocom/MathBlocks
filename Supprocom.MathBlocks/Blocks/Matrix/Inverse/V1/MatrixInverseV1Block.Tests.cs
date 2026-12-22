namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>matrix.inverse@1</c> operation contract.</summary>
public sealed class MatrixInverseV1BlockTests
{
    /// <summary>Checks the <c>matrix.inverse@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("matrix.inverse@1");

    /// <summary>Checks the <c>matrix.inverse@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("matrix.inverse@1");

    /// <summary>Verifies that a tall matrix is refused before working memory is reserved.</summary>
    [Fact]
    public void ATallMatrixIsRefusedWithoutWorkingMemory()
    {
        const int rows = 100_000;
        var matrix = new MathBlockMatrix(rows, 1, new float[rows]);
        var before = GC.GetAllocatedBytesForCurrentThread();

        _ = Assert.ThrowsAny<ArgumentException>(() => MathBlockLinearAlgebra.TryInverse(matrix, out _));

        Assert.InRange(GC.GetAllocatedBytesForCurrentThread() - before, 0, 1 << 20);
    }
}
