using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Regression slopes and intercepts whose moments leave the float range.</summary>
[Collection("CudaCard")]
public sealed class MathBlockRegressionRangeTests
{
    private static readonly float[] X = [3f, -1.25f, 0.3f, 7f, -5.5f, 0.7f, 2f, -0.25f];
    private static readonly float[] Y = [1f, 2.5f, -0.3f, 4f, -6f, 0.1f, 5f, -1f];
    private static readonly string[] Sources = ["statistics.linear-slope", "statistics.linear-intercept"];

    /// <summary>Verifies a slope and an intercept of an x whose squared deviations underflow.</summary>
    [Fact]
    public void ATinySpreadOfXKeepsItsSlope()
    {
        float[] x = [MathF.ScaleB(3f, -74), 0f];
        float[] y = [1f, -1f];
        AssertBits(MathF.ScaleB(1f, 75) / 3f, LinearSlope(x, y));
        AssertBits(-1f, LinearIntercept(x, y));
    }

    /// <summary>Verifies slopes at both sides of the upper limit of x, with the rounded mean of the plain formula.</summary>
    [Fact]
    public void ALargeXKeepsItsSlope()
    {
        // The mean of x rounds to its first value, so the computed slopes are those of one deviation from it.
        float[] near = [MathF.ScaleB(1f, 20), MathF.ScaleB(1f, 20) + 0.125f];
        float[] steep = [0f, MathF.ScaleB(1f, 124)];
        AssertBits(MathF.ScaleB(1f, 126), LinearSlope(near, steep));
        var intercept = CompensatedSum(steep) / 2f - MathF.ScaleB(1f, 126) * (CompensatedSum(near) / 2f);
        AssertBits(intercept, LinearIntercept(near, steep));
        AssertBits(MathF.ScaleB(1f, -48), LinearSlope(Far, [0f, 1f]));
    }

    private static readonly float[] Far = [MathF.ScaleB(1f, 70), MathF.ScaleB(1f, 70) + MathF.ScaleB(1f, 47)];

    /// <summary>Verifies each side moves the slope and the intercept by its own power of two.</summary>
    [Fact]
    public void ScalingASideScalesTheFit()
    {
        foreach (var (k, j) in (ReadOnlySpan<(int, int)>)[(-100, -100), (100, 40), (-60, 40), (60, -40), (20, 100)])
        {
            var x = Scale(X, k);
            var y = Scale(Y, j);
            AssertBits(MathF.ScaleB(LinearSlope(X, Y), j - k), LinearSlope(x, y));
            AssertBits(MathF.ScaleB(LinearIntercept(X, Y), j), LinearIntercept(x, y));
        }
    }

    /// <summary>Verifies ordinary values keep the bits of the plain formulas.</summary>
    [Fact]
    public void OrdinaryValuesKeepTheirBits()
    {
        var xMean = CompensatedSum(X) / X.Length;
        var yMean = CompensatedSum(Y) / Y.Length;
        var squares = 0f;
        var products = 0f;
        for (var index = 0; index < X.Length; index++)
        {
            squares += (X[index] - xMean) * (X[index] - xMean);
            products += (X[index] - xMean) * (Y[index] - yMean);
        }

        var slope = products / X.Length / (squares / X.Length);
        AssertBits(slope, LinearSlope(X, Y));
        AssertBits(yMean - slope * xMean, LinearIntercept(X, Y));
    }

    private static float LinearSlope(float[] x, float[] y) =>
        MathBlockCatalog.Standard.Get("statistics.linear-slope").Evaluate([MathBlockValue.Vector(x), MathBlockValue.Vector(y)]).AsScalar();

    private static float LinearIntercept(float[] x, float[] y) =>
        MathBlockCatalog.Standard.Get("statistics.linear-intercept").Evaluate([MathBlockValue.Vector(x), MathBlockValue.Vector(y)]).AsScalar();

    /// <summary>Verifies each window of a series whose magnitude jumps takes its own scales.</summary>
    [Fact]
    public void WindowsOfASeriesWithAJumpGiveTheBlocksBits()
    {
        var series = Jump();
        foreach (var width in (int[])[3, 6])
        {
            foreach (var source in Sources)
            {
                var result = Evaluate($"window.{source}@1", PairInputs(series, width)).AsVector();
                for (var end = width - 1; end < series.Length; end++)
                {
                    var window = MathBlockValue.Vector(series[(end - width + 1)..(end + 1)]);
                    AssertBits(Evaluate($"{source}@1", window, window).AsScalar(), result[end]);
                }
            }
        }
    }

    private static MathBlockValue[] PairInputs(float[] series, int width) =>
        [MathBlockValue.Vector(series), MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        foreach (var (k, j) in (ReadOnlySpan<(int, int)>)[(0, 0), (-100, 20), (60, -40), (-74, 0)])
        {
            foreach (var source in Sources)
                AssertDevice($"{source}@1", MathBlockValue.Vector(Scale(X, k)), MathBlockValue.Vector(Scale(Y, j)));
        }

        foreach (var source in Sources)
        {
            AssertDevice(
                $"{source}@1",
                MathBlockValue.Vector([MathF.ScaleB(1f, 20), MathF.ScaleB(1f, 20) + 0.125f]),
                MathBlockValue.Vector([0f, MathF.ScaleB(1f, 124)]));
            AssertDevice($"{source}@1", MathBlockValue.Vector(Far), MathBlockValue.Vector([0f, 1f]));
        }

        foreach (var width in (int[])[3, 6])
        {
            foreach (var source in Sources)
                AssertDevice($"window.{source}@1", PairInputs(Jump(), width));
        }
    }
}
