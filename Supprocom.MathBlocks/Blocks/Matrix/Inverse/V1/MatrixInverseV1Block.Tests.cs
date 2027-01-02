namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the cases of <c>matrix.inverse@1</c> that go beyond the shared operation contract.</summary>
public sealed class MatrixInverseV1BlockTests
{
    private static readonly MathBlockOperation Operation = MathBlockCatalog.Standard.Get("matrix.inverse", 1);

    /// <summary>Verifies that a tall matrix is refused before working memory is reserved.</summary>
    [Fact]
    public void ATallMatrixIsRefusedWithoutWorkingMemory()
    {
        const int rows = 100_000;
        var matrix = MathBlockValue.Matrix(new MathBlockMatrix(rows, 1, new float[rows]));
        var before = GC.GetAllocatedBytesForCurrentThread();

        _ = Assert.Throws<InvalidOperationException>(() => Operation.Evaluate([matrix]));

        Assert.InRange(GC.GetAllocatedBytesForCurrentThread() - before, 0, 1 << 20);
    }
}
