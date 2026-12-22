using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the eigenvalue operations on matrices with NaN entries and with entries near the largest float: the largest magnitude of all
/// entries sets a power-of-two scale, and a NaN or an infinity gives an invalid result.
/// </summary>
public sealed class MathBlockEigenvalueScaleTests
{
    private static MathBlockValue Run(string identity, params MathBlockValue[] values)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);
        return MathBlocksCoreCLRWorker.Shared.Execute(program, inputs)["result"];
    }

    private static MathBlockMatrix Square(int size, params float[] values) => new(size, size, values);

    // The public constructor takes finite values only, so the infinities come from a sum that overflows and the NaN from their difference.
    private static MathBlockMatrix WithNaN(MathBlockMatrix positions, MathBlockMatrix rest)
    {
        var infinite = MathBlockLinearAlgebra.Add(positions, positions);
        return MathBlockLinearAlgebra.Add(MathBlockLinearAlgebra.Subtract(infinite, infinite), rest);
    }

    private static void AssertClose(float expected, float actual) =>
        Assert.InRange(actual, expected - (MathF.Abs(expected) * 1e-6f), expected + (MathF.Abs(expected) * 1e-6f));

    /// <summary>Verifies a NaN anywhere in the matrix reaches the result.</summary>
    [Fact]
    public void NaNEntryGivesNaNEigenvalues()
    {
        var above = WithNaN(
            Square(3, 0f, 3e38f, 0f, 3e38f, 0f, 0f, 0f, 0f, 0f),
            Square(3, 1f, 0f, 0f, 0f, 2f, 0f, 0f, 0f, 3f));
        var below = WithNaN(Square(2, 0f, 0f, 3e38f, 0f), Square(2, 1f, 0f, 0f, 2f));
        Assert.All(MathBlockLinearAlgebra.SymmetricEigenvalues(above), value => Assert.True(float.IsNaN(value)));
        Assert.All(MathBlockLinearAlgebra.SymmetricEigenvalues(below), value => Assert.True(float.IsNaN(value)));
    }

    /// <summary>Verifies the eigenvalues where twice an entry is above the largest float.</summary>
    [Fact]
    public void EntriesNearTheLargestFloatGiveTheirEigenvalues()
    {
        var values = MathBlockLinearAlgebra.SymmetricEigenvalues(Square(2, 0f, 1.8e38f, 1.8e38f, 1e38f));
        AssertClose(-1.3681539e38f, values[0]);
        AssertClose(2.3681539e38f, values[1]);
    }

    /// <summary>Verifies the algebraic connectivity of a graph whose weighted degree is above the largest float.</summary>
    [Fact]
    public void GraphWithADegreeAboveTheLargestFloatGivesItsConnectivity()
    {
        var graph = new MathBlockGraph(3, [new MathBlockGraphEdge(0, 1, 3e38f), new MathBlockGraphEdge(0, 2, 3e38f)]);
        AssertClose(3e38f, MathBlockGraphMath.AlgebraicConnectivity(graph));
    }

    /// <summary>Verifies the spectral norm of a matrix whose squares are above the largest float.</summary>
    [Fact]
    public void SpectralNormOfEntriesWithOverflowingSquares()
    {
        AssertClose(2e19f, MathBlockAdvanced.SpectralNorm(Square(2, 2e19f, 0f, 0f, 1f), 0));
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
        using var compiled = new MathBlocksCUDAWorker().CompileWithOptions(program, MathBlocksCudaOptions.Default, inputs);
        var cuda = compiled.Execute(inputs)["result"];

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
        var matrix = MathBlockValue.Matrix(Square(2, 0f, entry, entry, 1e18f));
        MathBlockValue[] values = identity.StartsWith("matrix.spectral-norm", StringComparison.Ordinal)
            ? [matrix, MathBlockValue.Scalar(32f)]
            : [matrix];
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);

        var coreclr = Run(identity, values);
        using var compiled = new MathBlocksCUDAWorker().CompileWithOptions(program, MathBlocksCudaOptions.Default, inputs);
        var cuda = compiled.Execute(inputs)["result"];

        Assert.True(coreclr.IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda), identity);
    }
}
