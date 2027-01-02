
namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the robustness of the eigenvalue operations.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockEigenvalueScaleTests
{
    private static MathBlockValue Run(string identity, params MathBlockValue[] values)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);
        return new MathBlocksCoreCLRWorker().Execute(program, inputs).Outputs["result"];
    }

    private static MathBlockMatrix Square(int size, params float[] values) => new(size, size, values);

    private static void AssertClose(float expected, float actual) =>
        Assert.InRange(actual, expected - (MathF.Abs(expected) * 1e-6f), expected + (MathF.Abs(expected) * 1e-6f));

    /// <summary>Verifies nonfinite entries above or below the diagonal are rejected and give invalid eigenvalues.</summary>
    [Fact]
    public void NaNEntryGivesNaNEigenvalues()
    {
        var matrixAdd = MathBlockCatalog.Standard.Get("matrix.add");
        var symmetricEigenvalues = MathBlockCatalog.Standard.Get("matrix.symmetric-eigenvalues");
        var aboveInput = MathBlockValue.Matrix(Square(3, 0f, 3e38f, 0f, 3e38f, 0f, 0f, 0f, 0f, 0f));
        var belowInput = MathBlockValue.Matrix(Square(2, 0f, 0f, 3e38f, 0f));

        var above = matrixAdd.Evaluate([aboveInput, aboveInput]);
        var below = matrixAdd.Evaluate([belowInput, belowInput]);

        Assert.False(above.IsValid);
        Assert.False(below.IsValid);
        Assert.False(symmetricEigenvalues.Evaluate([above]).IsValid);
        Assert.False(symmetricEigenvalues.Evaluate([below]).IsValid);
        Assert.Throws<ArgumentException>(() => new MathBlockMatrix(2, 2, [1f, float.NaN, 0f, 2f]));
        Assert.Throws<ArgumentException>(() => new MathBlockMatrix(2, 2, [1f, 0f, float.NaN, 2f]));
    }

    /// <summary>Verifies the eigenvalues of large entries.</summary>
    [Fact]
    public void EntriesNearTheLargestFloatGiveTheirEigenvalues()
    {
        var values = MathBlockCatalog.Standard.Get("matrix.symmetric-eigenvalues")
            .Evaluate([MathBlockValue.Matrix(Square(2, 0f, 1.8e38f, 1.8e38f, 1e38f))])
            .AsVector();
        AssertClose(-1.3681539e38f, values[0]);
        AssertClose(2.3681539e38f, values[1]);
    }

    /// <summary>Verifies the algebraic connectivity of a graph with large weights.</summary>
    [Fact]
    public void GraphWithADegreeAboveTheLargestFloatGivesItsConnectivity()
    {
        var graph = new MathBlockGraph(3, [new MathBlockGraphEdge(0, 1, 3e38f), new MathBlockGraphEdge(0, 2, 3e38f)]);
        AssertClose(
            3e38f,
            MathBlockCatalog.Standard.Get("graph.algebraic-connectivity").Evaluate([MathBlockValue.Graph(graph)]).AsScalar());
    }

    /// <summary>Verifies the spectral norm of large entries.</summary>
    [Fact]
    public void SpectralNormOfEntriesWithOverflowingSquares()
    {
        AssertClose(
            2e19f,
            MathBlockCatalog.Standard.Get("matrix.spectral-norm")
                .Evaluate([MathBlockValue.Matrix(Square(2, 2e19f, 0f, 0f, 1f)), MathBlockValue.Scalar(32f)])
                .AsScalar());
    }

    /// <summary>Verifies the device gives the CoreCLR bits where a scaled entry is subnormal: entries of 2^100 and 2^-100 in one matrix.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLRWhereAScaledEntryIsSubnormal()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var large = MathF.ScaleB(1f, 100);
        var small = MathF.ScaleB(1f, -100);
        MathBlockValue[] values = [MathBlockValue.Matrix(Square(2, large, small, small, small))];
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build("matrix.symmetric-eigenvalues@1", values);

        var coreclr = Run("matrix.symmetric-eigenvalues@1", values);
        var cuda = MathBlockCudaHarness.Execute(program, inputs)["result"];

        Assert.True(coreclr.IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda));
    }

    /// <summary>Verifies the device gives the CoreCLR bits where the matrix or the weights are scaled.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData("matrix.symmetric-eigenvalues@1", 1.8e38f)]
    [InlineData("matrix.largest-symmetric-eigenvalue@1", 1.8e38f)]
    [InlineData("matrix.smallest-symmetric-eigenvalue@1", 1.8e38f)]
    [InlineData("matrix.spectral-norm@1", 2e19f)]
    public void CUDAMatchesCoreCLROnScaledEntries(string identity, float entry)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        ArgumentNullException.ThrowIfNull(identity);
        var matrix = MathBlockValue.Matrix(Square(2, 0f, entry, entry, 1e18f));
        MathBlockValue[] values = identity.StartsWith("matrix.spectral-norm", StringComparison.Ordinal)
            ? [matrix, MathBlockValue.Scalar(32f)]
            : [matrix];
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);

        var coreclr = Run(identity, values);
        var cuda = MathBlockCudaHarness.Execute(program, inputs)["result"];

        Assert.True(coreclr.IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda), identity);
    }
}
