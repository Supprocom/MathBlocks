using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Variances and covariances whose sums of squares leave the float range.</summary>
public sealed class MathBlockVarianceRangeTests
{
    private static readonly float[] Left = [3f, -1.25f, 0.3f, 7f, -5.5f, 0.7f, 2f, -0.25f];
    private static readonly float[] Right = [1f, 2.5f, -0.3f, 4f, -6f, 0.1f, 5f, -1f];

    // 64 values of alternating sign: the sum of their squares is 2^128, their mean square 2^122.
    private static float[] Wide() => [.. Enumerable.Range(0, 64).Select(index => MathF.ScaleB(index % 2 == 0 ? 1f : -1f, 61))];

    /// <summary>Verifies a mean of squares that is representable although the sum is not.</summary>
    [Fact]
    public void ALargeSumOfSquaresKeepsItsMean()
    {
        var values = Wide();
        var ones = Enumerable.Repeat(1f, values.Length).ToArray();
        var expected = MathF.ScaleB(1f, 122);
        AssertBits(expected, MathBlockStatistics.PopulationVariance(values));
        AssertBits(MathF.ScaleB(64f / 63f, 122), MathBlockStatistics.SampleVariance(values));
        AssertBits(expected, MathBlockStatistics.PopulationCovariance(values, values));
        AssertBits(MathF.ScaleB(64f / 63f, 122), MathBlockStatistics.SampleCovariance(values, values));
        AssertBits(expected, MathBlockStatistics.WeightedPopulationVariance(values, ones));
        AssertBits(expected, MathBlockStatistics.CovarianceMatrix(new MathBlockMatrix(64, 1, values))[0, 0]);
    }

    /// <summary>Verifies f(x * 2^k) is f(x) * 2^2k, and each side of a covariance moves it by its own power.</summary>
    [Fact]
    public void ScalingTheValuesScalesTheVariance()
    {
        foreach (var k in (int[])[-50, -20, 20, 50])
        {
            var scaled = Scale(Left, k);
            AssertBits(MathF.ScaleB(MathBlockStatistics.PopulationVariance(Left), 2 * k), MathBlockStatistics.PopulationVariance(scaled));
            AssertBits(MathF.ScaleB(MathBlockStatistics.SampleVariance(Left), 2 * k), MathBlockStatistics.SampleVariance(scaled));
            AssertBits(
                MathF.ScaleB(MathBlockStatistics.WeightedPopulationVariance(Left, Right), 2 * k),
                MathBlockStatistics.WeightedPopulationVariance(scaled, Right));
        }

        foreach (var (k, j) in (ReadOnlySpan<(int, int)>)[(-100, 100), (100, -100), (-60, -60), (60, 40)])
        {
            AssertBits(
                MathF.ScaleB(MathBlockStatistics.PopulationCovariance(Left, Right), k + j),
                MathBlockStatistics.PopulationCovariance(Scale(Left, k), Scale(Right, j)));
            AssertBits(
                MathF.ScaleB(MathBlockStatistics.SampleCovariance(Left, Right), k + j),
                MathBlockStatistics.SampleCovariance(Scale(Left, k), Scale(Right, j)));
        }
    }

    /// <summary>Verifies ordinary values keep the bits of the plain formulas.</summary>
    [Fact]
    public void OrdinaryValuesKeepTheirBits()
    {
        var leftMean = CompensatedSum(Left) / Left.Length;
        var rightMean = CompensatedSum(Right) / Right.Length;
        var squares = 0f;
        var products = 0f;
        for (var index = 0; index < Left.Length; index++)
        {
            squares += (Left[index] - leftMean) * (Left[index] - leftMean);
            products += (Left[index] - leftMean) * (Right[index] - rightMean);
        }

        AssertBits(squares / Left.Length, MathBlockStatistics.PopulationVariance(Left));
        AssertBits(squares / Left.Length * Left.Length / (Left.Length - 1f), MathBlockStatistics.SampleVariance(Left));
        AssertBits(products / Left.Length, MathBlockStatistics.PopulationCovariance(Left, Right));
        AssertBits(products / Left.Length * Left.Length / (Left.Length - 1f), MathBlockStatistics.SampleCovariance(Left, Right));
    }

    /// <summary>Verifies each window of a series whose magnitude jumps takes its own scales.</summary>
    [Fact]
    public void WindowsOfASeriesWithAJumpGiveTheBlocksBits()
    {
        var series = Jump();
        foreach (var width in (int[])[3, 6])
        {
            foreach (var source in (string[])["statistics.population-variance", "statistics.sample-variance"])
            {
                var result = Evaluate($"window.{source}@1", WindowInputs(series, width)).AsVector();
                for (var end = width - 1; end < series.Length; end++)
                {
                    var window = MathBlockValue.Vector(series[(end - width + 1)..(end + 1)]);
                    AssertBits(Evaluate($"{source}@1", window).AsScalar(), result[end]);
                }
            }

            foreach (var source in (string[])["statistics.population-covariance", "statistics.sample-covariance"])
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
        foreach (var values in (float[][])[Left, Wide(), Scale(Left, -70), Scale(Left, 60)])
        {
            var value = MathBlockValue.Vector(values);
            AssertDevice("statistics.population-variance@1", value);
            AssertDevice("statistics.sample-variance@1", value);
            AssertDevice("statistics.population-standard-deviation@1", value);
            AssertDevice("statistics.sample-standard-deviation@1", value);
            AssertDevice("statistics.population-covariance@1", value, value);
            AssertDevice("statistics.sample-covariance@1", value, value);
            AssertDevice("statistics.weighted-population-variance@1", value, MathBlockValue.Vector([.. values.Select(_ => 1f)]));
            AssertDevice("statistics.covariance-matrix@1", MathBlockValue.Matrix(new MathBlockMatrix(values.Length / 2, 2, values)));
        }

        foreach (var width in (int[])[3, 6])
        {
            AssertDevice("window.statistics.population-variance@1", WindowInputs(Jump(), width));
            AssertDevice("window.statistics.sample-variance@1", WindowInputs(Jump(), width));
            AssertDevice("window.statistics.population-covariance@1", PairInputs(Jump(), width));
            AssertDevice("window.statistics.sample-covariance@1", PairInputs(Jump(), width));
        }
    }
}
