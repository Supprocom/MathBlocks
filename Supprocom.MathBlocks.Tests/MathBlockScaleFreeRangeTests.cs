using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Correlations and standardized moments whose moments leave the float range.</summary>
[Collection("CudaCard")]
public sealed class MathBlockScaleFreeRangeTests
{
    private static readonly float[] Left = [3f, -1.25f, 0.3f, 7f, -5.5f, 0.7f, 2f, -0.25f];
    private static readonly float[] Right = [1f, 2.5f, -0.3f, 4f, -6f, 0.1f, 5f, -1f];

    private static float[] Pair(float value) => [value, -value];

    private static float[] Spike(int exponent) => [MathF.ScaleB(3f, exponent), 0f, 0f];

    /// <summary>Verifies the ratios whose numerators and denominators overflow or underflow.</summary>
    [Fact]
    public void RatiosOfMomentsOutsideTheRangeKeepTheirValues()
    {
        float[] unit = [1f, -1f];
        foreach (var x in (float[][])[Pair(MathF.ScaleB(1f, 70)), Pair(MathF.ScaleB(1.5f, -74))])
        {
            AssertBits(1f, PearsonCorrelation(x, unit));
            AssertBits(1f, LinearRSquared(x, unit));
        }

        AssertBits(-1f, Autocorrelation([MathF.ScaleB(1f, 70), MathF.ScaleB(-1f, 70), MathF.ScaleB(1f, 70)], 1));
        foreach (var x in (float[][])[Pair(MathF.ScaleB(1f, 35)), Pair(MathF.ScaleB(1.5f, -37))])
            AssertBits(1f, DistanceCorrelation(x, x));
        foreach (var exponent in (int[])[43, -60])
            Assert.Equal(0.70710678f, PopulationSkewness(Spike(exponent)), 1e-4f);
        foreach (var exponent in (int[])[32, -40])
            AssertBits(-1.5f, PopulationExcessKurtosis(Spike(exponent)));
    }

    /// <summary>Verifies the ratios do not move when a side is scaled by a power of two.</summary>
    [Fact]
    public void ScalingASideDoesNotMoveARatio()
    {
        foreach (var (k, j) in (ReadOnlySpan<(int, int)>)[(-100, 100), (100, -100), (-60, -40), (60, 40)])
        {
            var left = Scale(Left, k);
            var right = Scale(Right, j);
            AssertBits(PearsonCorrelation(Left, Right), PearsonCorrelation(left, right));
            AssertBits(DistanceCorrelation(Left, Right), DistanceCorrelation(left, right));
            AssertBits(PopulationExcessKurtosis(Left), PopulationExcessKurtosis(left));
        }

        // The power 1.5 of the second moment is exp(1.5 ln), so skewness repeats its bits only between inputs with the same scaled values.
        foreach (var (first, second) in (ReadOnlySpan<(int, int)>)[(-100, -60), (60, 100)])
            AssertBits(PopulationSkewness(Scale(Left, first)), PopulationSkewness(Scale(Left, second)));
    }

    /// <summary>Verifies ordinary values keep the bits of the plain formulas.</summary>
    [Fact]
    public void OrdinaryValuesKeepTheirBits()
    {
        var leftMean = CompensatedSum(Left) / Left.Length;
        var rightMean = CompensatedSum(Right) / Right.Length;
        var leftSquares = 0f;
        var rightSquares = 0f;
        var products = 0f;
        var cubes = 0f;
        var fourths = 0f;
        for (var index = 0; index < Left.Length; index++)
        {
            var x = Left[index] - leftMean;
            var y = Right[index] - rightMean;
            leftSquares += x * x;
            rightSquares += y * y;
            products += x * y;
            cubes += x * x * x;
            fourths += x * x * (x * x);
        }

        var second = leftSquares / Left.Length;
        AssertBits(
            products / Left.Length / (MathF.Sqrt(second) * MathF.Sqrt(rightSquares / Right.Length)),
            PearsonCorrelation(Left, Right));
        AssertBits(cubes / Left.Length / Power(second, 1.5f), PopulationSkewness(Left));
        AssertBits(fourths / Left.Length / (second * second) - 3f, PopulationExcessKurtosis(Left));
    }

    private static float PearsonCorrelation(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("statistics.pearson-correlation").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    private static float LinearRSquared(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("statistics.linear-r-squared").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    private static float Autocorrelation(float[] values, int lag) =>
        MathBlockCatalog.Standard.Get("statistics.autocorrelation").Evaluate([MathBlockValue.Vector(values), MathBlockValue.Scalar(lag)]).AsScalar();

    private static float DistanceCorrelation(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("statistics.distance-correlation").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    private static float PopulationSkewness(float[] values) =>
        MathBlockCatalog.Standard.Get("statistics.population-skewness").Evaluate([MathBlockValue.Vector(values)]).AsScalar();

    private static float PopulationExcessKurtosis(float[] values) =>
        MathBlockCatalog.Standard.Get("statistics.population-excess-kurtosis").Evaluate([MathBlockValue.Vector(values)]).AsScalar();

    private static float Power(float value, float exponent) =>
        MathBlockCatalog.Standard.Get("scalar.power").Evaluate([MathBlockValue.Scalar(value), MathBlockValue.Scalar(exponent)]).AsScalar();

    /// <summary>Verifies each window of a series whose magnitude jumps takes its own scales.</summary>
    [Fact]
    public void WindowsOfASeriesWithAJumpGiveTheBlocksBits()
    {
        var series = Jump();
        foreach (var width in (int[])[3, 6])
        {
            foreach (var source in (string[])["statistics.population-skewness", "statistics.population-excess-kurtosis"])
            {
                var result = Evaluate($"window.{source}@1", WindowInputs(series, width)).AsVector();
                for (var end = width - 1; end < series.Length; end++)
                {
                    var window = MathBlockValue.Vector(series[(end - width + 1)..(end + 1)]);
                    AssertBits(Evaluate($"{source}@1", window).AsScalar(), result[end]);
                }
            }

            foreach (var source in PairSources)
            {
                var version = MathBlockWindowTestSupport.WindowFormVersion(source);
                var result = Evaluate($"window.{source}@{version}", PairInputs(series, width)).AsVector();
                for (var end = width - 1; end < series.Length; end++)
                {
                    var window = MathBlockValue.Vector(series[(end - width + 1)..(end + 1)]);
                    var expected = Evaluate($"{source}@1", window, window).AsScalar();
                    // A window form of another version computes in float: its row is near its source, not its bits.
                    if (version == 1)
                        AssertBits(expected, result[end]);
                    else
                        Assert.Equal(expected, result[end], 1e-4f);
                }
            }
        }
    }

    private static readonly string[] PairSources =
    [
        "statistics.pearson-correlation", "statistics.linear-r-squared", "statistics.spearman-correlation", "statistics.distance-correlation"
    ];

    private static MathBlockValue[] PairInputs(float[] series, int width) =>
        [MathBlockValue.Vector(series), MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        foreach (var (k, j) in (ReadOnlySpan<(int, int)>)[(0, 0), (-100, 100), (70, -60)])
        {
            var left = MathBlockValue.Vector(Scale(Left, k));
            var right = MathBlockValue.Vector(Scale(Right, j));
            foreach (var source in PairSources)
                AssertDevice($"{source}@1", left, right);
            AssertDevice("statistics.autocorrelation@1", left, MathBlockValue.Scalar(2f));
            AssertDevice("statistics.population-skewness@1", left);
            AssertDevice("statistics.population-excess-kurtosis@1", left);
        }

        foreach (var width in (int[])[3, 6])
        {
            foreach (var source in PairSources)
                AssertDevice($"window.{source}@{MathBlockWindowTestSupport.WindowFormVersion(source)}", PairInputs(Jump(), width));
            AssertDevice("window.statistics.population-skewness@1", WindowInputs(Jump(), width));
            AssertDevice("window.statistics.population-excess-kurtosis@1", WindowInputs(Jump(), width));
        }
    }
}
