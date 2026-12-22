using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Complex quotients whose squared divisor leaves the float range.</summary>
public sealed class MathBlockComplexDivideRangeTests
{
    private static readonly Complex Left = new(3f, -1.25f);
    private static readonly Complex Right = new(0.7f, 7f);

    private static Complex Scale(Complex value, int k) =>
        new(MathF.ScaleB(value.Real, k), MathF.ScaleB(value.Imaginary, k));

    private static void AssertParts(float real, float imaginary, Complex actual)
    {
        AssertBits(real, actual.Real);
        AssertBits(imaginary, actual.Imaginary);
    }

    /// <summary>Verifies quotients by a large and by a small divisor.</summary>
    [Fact]
    public void LargeAndSmallDivisorsKeepTheirQuotients()
    {
        var small = MathF.ScaleB(1f, -70);
        AssertParts(small, small, MathBlockComplex.Divide(new Complex(1f, 1f), new Complex(MathF.ScaleB(1f, 70), 0f)));
        var tiny = new Complex(MathF.ScaleB(1f, -80), 0f);
        AssertParts(1f, 0f, MathBlockComplex.Divide(tiny, tiny));
    }

    /// <summary>Verifies each side moves the quotient by its own power of two.</summary>
    [Fact]
    public void ScalingASideScalesTheQuotient()
    {
        var quotient = MathBlockComplex.Divide(Left, Right);
        foreach (var (k, j) in (ReadOnlySpan<(int, int)>)[(-100, -100), (100, 100), (-60, 40), (60, -40), (100, 0)])
        {
            var expected = Scale(quotient, k - j);
            AssertParts(expected.Real, expected.Imaginary, MathBlockComplex.Divide(Scale(Left, k), Scale(Right, j)));
        }
    }

    /// <summary>Verifies ordinary numbers keep the bits of the plain formula.</summary>
    [Fact]
    public void OrdinaryNumbersKeepTheirBits()
    {
        float a = 3f, b = -1.25f, c = 0.7f, d = 7f;
        var denominator = c * c + d * d;
        AssertParts((a * c + b * d) / denominator, (b * c - a * d) / denominator, MathBlockComplex.Divide(Left, Right));
    }

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        foreach (var (k, j) in (ReadOnlySpan<(int, int)>)[(0, 0), (0, 70), (-80, -80), (100, -40), (-140, 100)])
            AssertDevice("complex.divide@1", MathBlockValue.Complex(Scale(Left, k)), MathBlockValue.Complex(Scale(Right, j)));
    }
}
