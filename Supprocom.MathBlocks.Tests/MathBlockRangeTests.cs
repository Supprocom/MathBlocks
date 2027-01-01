namespace Supprocom.MathBlocks.Tests;

/// <summary>Operations whose intermediate values left the range of a single while the result is in it, or the other way round.</summary>
public sealed class MathBlockRangeTests
{
    /// <summary>The squared magnitude of 2^-80 is below the smallest single.</summary>
    [Fact]
    public void ComplexDivideBySmallDivisorIsOne()
    {
        var small = MathF.ScaleB(1f, -80);

        var quotient = MathBlockComplex.Divide(new Complex(small, 0f), new Complex(small, 0f));

        Assert.Equal(1f, quotient.Real);
        Assert.Equal(0f, quotient.Imaginary);
    }

    /// <summary>e^89 is above the largest single; the diagonal entries are lost when the one is added before the squarings.</summary>
    [Theory]
    [InlineData(89f, 1e20f, 89f)]
    [InlineData(50f, 1e30f, -50f)]
    public void MatrixExponentialThatOverflowsIsNotFinite(float first, float corner, float last)
    {
        var result = MathBlockAdvanced.MatrixExponential(new MathBlockMatrix(2, 2, [first, corner, 0f, last]));

        Assert.False(float.IsFinite(result[0, 0]) && float.IsFinite(result[0, 1]) && float.IsFinite(result[1, 1]));
    }

    /// <summary>Each product of the deviations is 2^127, their sum is above the largest single and their mean is not.</summary>
    [Fact]
    public void CovarianceOfLargeValuesIsItsMean()
    {
        float large = MathF.ScaleB(1f, 64), half = MathF.ScaleB(1f, 63);

        var covariance = MathBlockStatistics.PopulationCovariance([large, -large, large, -large], [half, -half, half, -half]);

        Assert.Equal(MathF.ScaleB(1f, 127), covariance);
    }

    /// <summary>
    /// Verifies pairwise scaling follows the largest pair product rather than scaling an entire series by its maximum magnitude:
    /// the zero-paired 1e38 entries must not underflow the active 1e-30 * 1 pairs to zero.
    /// </summary>
    [Fact]
    public void PairwiseScaledCovarianceAndMatrixPreserveTinyActivePairs()
    {
        float[] x = [1e38f, -1e38f, 1e-30f, -1e-30f];
        float[] y = [0f, 0f, 1f, -1f];

        Assert.Equal(5e-31f, MathBlockStatistics.PopulationCovariance(x, y));
        Assert.Equal(5e-31f, MathBlockStatistics.PopulationCovariance(y, x));
        Assert.Equal(5e-31f * 4f / 3f, MathBlockStatistics.SampleCovariance(x, y));
        Assert.Equal(1e-30f, MathBlockStatistics.LinearSlope(y, x));
        Assert.Equal(0f, MathBlockStatistics.LinearIntercept(y, x));

        var matrix = MathBlockLinearAlgebra.CovarianceMatrix(new MathBlockMatrix(4, 2, [
            1e38f, 0f,
            -1e38f, 0f,
            1e-30f, 1f,
            -1e-30f, -1f
        ]));
        Assert.Equal(5e-31f, matrix[0, 1]);
        Assert.Equal(5e-31f, matrix[1, 0]);
        Assert.Equal(0.5f, matrix[1, 1]);

        var finiteMatrix = MathBlockLinearAlgebra.CovarianceMatrix(new MathBlockMatrix(4, 2, [
            1e18f, 0f,
            -1e18f, 0f,
            1e-30f, 1f,
            -1e-30f, -1f
        ]));
        Assert.Equal(5e-31f, finiteMatrix[0, 1]);
        Assert.Equal(5e-31f, finiteMatrix[1, 0]);
        Assert.Equal(0.5f, finiteMatrix[1, 1]);
        Assert.True(float.IsFinite(finiteMatrix[0, 0]));
    }

    /// <summary>
    /// Verifies the covariance that the two series' own scales alone give as 0: beside 1e20, the deviations 1e-30 and -1e-30 vanish when scaled.
    /// </summary>
    [Fact]
    public void CovarianceOfTinyPairsBesideHugeValuesIsKept() =>
        Assert.Equal(5e-31f, MathBlockStatistics.PopulationCovariance([1e20f, -1e20f, 1e-30f, -1e-30f], [0f, 0f, 1f, -1f]));

    /// <summary>The line through (0, -3e38) and (4, 3e38), and a tiny-x / huge-y line whose intercept stays in range.</summary>
    [Fact]
    public void SlopeAndInterceptOfLargeValuesAreFinite()
    {
        const float Large = 3e38f;

        Assert.Equal(Large / 2f, MathBlockStatistics.LinearSlope([0f, 4f], [-Large, Large]));
        Assert.Equal(-Large, MathBlockStatistics.LinearIntercept([0f, 4f], [-Large, Large]));
        Assert.Equal(1f, MathBlockStatistics.LinearSlope([0f, MathF.ScaleB(1f, -99)], [-MathF.ScaleB(1f, -100), MathF.ScaleB(1f, -100)]));
        Assert.Equal(-MathF.ScaleB(1f, 125), MathBlockStatistics.LinearIntercept(
            [MathF.ScaleB(1f, -100), MathF.ScaleB(1f, -99)],
            [MathF.ScaleB(1f, 125), 3f * MathF.ScaleB(1f, 125)]));
    }

    /// <summary>The sum of the weighted values and of the weighted squares is above the largest single.</summary>
    [Fact]
    public void WeightedMeanAndVarianceOfLargeValuesAreFinite()
    {
        var value = MathF.ScaleB(1f, 63);

        Assert.Equal(3e38f, MathBlockStatistics.WeightedMean([3e38f, 3e38f], [1f, 1f]));
        Assert.Equal(MathF.ScaleB(1f, 126), MathBlockStatistics.WeightedPopulationVariance([value, -value], [4f, 4f]));
        Assert.Equal(1e-30f, MathBlockStatistics.WeightedMean([3e38f, 1e-30f], [0f, 1f]));
    }

    /// <summary>The distance between 3e38 and -3e38 is above the largest single, the energy distance is its root times the root of two.</summary>
    [Fact]
    public void EnergyDistanceOfLargeValuesIsFinite()
    {
        var distance = MathBlockTransport.EnergyDistance([3e38f], [-3e38f]);

        Assert.Equal((float)Math.Sqrt(4d * 3e38f), distance);
    }

    /// <summary>A right triangle with legs of 1e30 has all three edges; the squares of its coordinates are above the largest single.</summary>
    [Theory]
    [InlineData(1e30f)]
    [InlineData(1e-30f)]
    public void DelaunayGraphOfExtremeCoordinatesHasTheTriangle(float leg)
    {
        var graph = MathBlockGeometry.DelaunayGraph([new(0f, 0f), new(leg, 0f), new(0f, leg)]);

        Assert.Equal(3, graph.Count);
    }
}
