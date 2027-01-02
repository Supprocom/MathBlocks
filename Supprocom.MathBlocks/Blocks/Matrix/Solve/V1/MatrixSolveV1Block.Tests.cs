namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the cases of <c>matrix.solve@1</c> that go beyond the shared operation contract.</summary>
public sealed class MatrixSolveV1BlockTests
{
    private static readonly MathBlockOperation Operation = MathBlockCatalog.Standard.Get("matrix.solve", 1);

    /// <summary>Verifies that a wide matrix is refused while its leading square solves normally.</summary>
    [Fact]
    public void AWideMatrixIsReadAsItsLeadingSquare()
    {
        var wide = MathBlockValue.Matrix(new MathBlockMatrix(2, 3, [1f, 0f, 5f, 0f, 1f, 5f]));
        var right = MathBlockValue.Vector([1f, 2f]);

        _ = Assert.Throws<InvalidOperationException>(() => Operation.Evaluate([wide, right]));

        var square = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 0f, 0f, 1f]));
        var solution = Operation.Evaluate([square, right]);
        Assert.True(solution.IsValid);
        Assert.Equal([1f, 2f], solution.AsVector().ToArray());
    }

    /// <summary>Verifies that a tall matrix is refused before working memory is reserved.</summary>
    [Fact]
    public void ATallMatrixIsRefusedWithoutWorkingMemory()
    {
        const int rows = 100_000;
        var matrix = MathBlockValue.Matrix(new MathBlockMatrix(rows, 1, new float[rows]));
        var right = MathBlockValue.Vector(new float[rows]);
        var before = GC.GetAllocatedBytesForCurrentThread();

        _ = Assert.Throws<InvalidOperationException>(() => Operation.Evaluate([matrix, right]));

        Assert.InRange(GC.GetAllocatedBytesForCurrentThread() - before, 0, 1 << 20);
    }

    /// <summary>Verifies that a right side longer than the matrix row count is refused.</summary>
    [Fact]
    public void TheExtraEntriesOfALongerRightSideAreNotRead()
    {
        var matrix = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 0f, 0f, 1f]));
        var right = MathBlockValue.Vector([1f, 2f, 3f]);

        _ = Assert.Throws<InvalidOperationException>(() => Operation.Evaluate([matrix, right]));
    }
}
