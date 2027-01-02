using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Arguments that enter linearly are not scaled: large values can cancel or carry weight 0, and a small one then is the
/// result. Each expected value is the plain formula.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockLinearArgumentTests
{
    private static readonly float[] Cancelling = [1e38f, -1e38f, 1e-20f];
    private static readonly float[] Last = [0f, 0f, 1f];
    private static readonly float[] Outlier = [MathF.ScaleB(1f, 100), 1f, 2f];
    private static readonly float[] Weights = [0f, 1f, 1f];
    private static readonly float[] CancellingSlope = [1e30f, -1e30f, 1e-20f];

    private static float Covariance(float[] left, float[] right)
    {
        var leftMean = CompensatedSum(left) / left.Length;
        var rightMean = CompensatedSum(right) / right.Length;
        var sum = 0f;
        for (var index = 0; index < left.Length; index++)
            sum += (left[index] - leftMean) * (right[index] - rightMean);
        return sum / left.Length;
    }

    /// <summary>Verifies a covariance of large values that cancel.</summary>
    [Fact]
    public void ACovarianceKeepsTheSmallValue() =>
        AssertBits(
            Covariance(Cancelling, Last),
            Evaluate("statistics.population-covariance@1", MathBlockValue.Vector(Cancelling), MathBlockValue.Vector(Last)).AsScalar());

    /// <summary>Verifies a weighted variance whose largest value has weight 0.</summary>
    [Fact]
    public void AValueOfWeightZeroDoesNotMoveTheVariance() =>
        AssertBits(
            0.25f,
            Evaluate("statistics.weighted-population-variance@1", MathBlockValue.Vector(Outlier), MathBlockValue.Vector(Weights)).AsScalar());

    /// <summary>Verifies a slope of large ordinates that cancel.</summary>
    [Fact]
    public void ASlopeKeepsTheSmallOrdinate() =>
        AssertBits(
            Covariance(Last, CancellingSlope) / Covariance(Last, Last),
            Evaluate("statistics.linear-slope@1", MathBlockValue.Vector(Last), MathBlockValue.Vector(CancellingSlope)).AsScalar());

    /// <summary>Verifies a quotient whose parts are far apart.</summary>
    [Fact]
    public void AQuotientKeepsItsSmallPart()
    {
        float real = MathF.ScaleB(1f, 127), imaginary = MathF.ScaleB(1f, -40);
        var quotient = Evaluate(
            "complex.divide@1",
            MathBlockValue.Complex(new Complex(real, imaginary)),
            MathBlockValue.Complex(new Complex(1f, 0f))).AsComplex();
        AssertBits((real * 1f + imaginary * 0f) / 1f, quotient.Real);
        AssertBits((imaginary * 1f - real * 0f) / 1f, quotient.Imaginary);
    }

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        AssertDevice("statistics.population-covariance@1", MathBlockValue.Vector(Cancelling), MathBlockValue.Vector(Last));
        AssertDevice("statistics.weighted-population-variance@1", MathBlockValue.Vector(Outlier), MathBlockValue.Vector(Weights));
        AssertDevice("statistics.linear-slope@1", MathBlockValue.Vector(Last), MathBlockValue.Vector(CancellingSlope));
        AssertDevice(
            "complex.divide@1",
            MathBlockValue.Complex(new Complex(MathF.ScaleB(1f, 127), MathF.ScaleB(1f, -40))),
            MathBlockValue.Complex(new Complex(1f, 0f)));
    }
}
