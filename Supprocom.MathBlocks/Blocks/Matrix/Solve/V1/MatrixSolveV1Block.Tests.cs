namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>matrix.solve@1</c> operation contract.</summary>
public sealed class MatrixSolveV1BlockTests
{
    /// <summary>Checks the <c>matrix.solve@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("matrix.solve@1");

    /// <summary>Checks the <c>matrix.solve@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("matrix.solve@1");

    /// <summary>Verifies that the function reads the leading square of a matrix with more columns than rows.</summary>
    [Fact]
    public void AWideMatrixIsReadAsItsLeadingSquare()
    {
        var matrix = new MathBlockMatrix(2, 3, [1f, 0f, 5f, 0f, 1f, 5f]);

        Assert.True(MathBlockLinearAlgebra.TrySolve(matrix, [1f, 2f], out var solution));
        Assert.Equal(new[] { 1f, 2f }, solution);
    }

    /// <summary>Verifies that a tall matrix is refused before working memory is reserved.</summary>
    [Fact]
    public void ATallMatrixIsRefusedWithoutWorkingMemory()
    {
        const int rows = 100_000;
        var matrix = new MathBlockMatrix(rows, 1, new float[rows]);
        var right = new float[rows];
        var before = GC.GetAllocatedBytesForCurrentThread();

        _ = Assert.ThrowsAny<ArgumentException>(() => MathBlockLinearAlgebra.TrySolve(matrix, right, out _));

        Assert.InRange(GC.GetAllocatedBytesForCurrentThread() - before, 0, 1 << 20);
    }

    /// <summary>Verifies that entries of a right side beyond the number of rows are not read.</summary>
    [Fact]
    public void TheExtraEntriesOfALongerRightSideAreNotRead()
    {
        var matrix = new MathBlockMatrix(2, 2, [1f, 0f, 0f, 1f]);

        Assert.True(MathBlockLinearAlgebra.TrySolve(matrix, [1f, 2f, 3f], out var solution));
        Assert.Equal(new[] { 1f, 2f }, solution);
    }
}
