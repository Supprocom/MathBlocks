namespace Supprocom.MathBlocks.Tests;

/// <summary>Operations whose intermediate values left the range of a single while the result is in it, or the other way round.</summary>
public sealed class MathBlockRangeTests
{
    private static Complex ComplexDivide(Complex left, Complex right) =>
        MathBlockCatalog.Standard.Get("complex.divide").Evaluate([MathBlockValue.Complex(left), MathBlockValue.Complex(right)]).AsComplex();

    private static float PopulationCovariance(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("statistics.population-covariance").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    private static float SampleCovariance(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("statistics.sample-covariance").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    private static float LinearSlope(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("statistics.linear-slope").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    private static float LinearIntercept(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("statistics.linear-intercept").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    private static float WeightedMean(float[] values, float[] weights) =>
        MathBlockCatalog.Standard.Get("statistics.weighted-mean").Evaluate([MathBlockValue.Vector(values), MathBlockValue.Vector(weights)]).AsScalar();

    private static float WeightedPopulationVariance(float[] values, float[] weights) =>
        MathBlockCatalog.Standard.Get("statistics.weighted-population-variance").Evaluate([MathBlockValue.Vector(values), MathBlockValue.Vector(weights)]).AsScalar();

    private static float EnergyDistance(float[] left, float[] right) =>
        MathBlockCatalog.Standard.Get("transport.energy-distance").Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right)]).AsScalar();

    /// <summary>The squared magnitude of 2^-80 is below the smallest single.</summary>
    [Fact]
    public void ComplexDivideBySmallDivisorIsOne()
    {
        var small = MathF.ScaleB(1f, -80);

        var quotient = ComplexDivide(new Complex(small, 0f), new Complex(small, 0f));

        Assert.Equal(1f, quotient.Real);
        Assert.Equal(0f, quotient.Imaginary);
    }

    /// <summary>e^89 is above the largest single; the diagonal entries are lost when the one is added before the squarings.</summary>
    [Theory]
    [InlineData(89f, 1e20f, 89f)]
    [InlineData(50f, 1e30f, -50f)]
    public void MatrixExponentialThatOverflowsIsNotFinite(float first, float corner, float last)
    {
        var result = MathBlockCatalog.Standard.Get("matrix.exponential")
            .Evaluate([MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [first, corner, 0f, last]))]);

        Assert.False(result.IsValid);
    }

    /// <summary>Each product of the deviations is 2^127, their sum is above the largest single and their mean is not.</summary>
    [Fact]
    public void CovarianceOfLargeValuesIsItsMean()
    {
        float large = MathF.ScaleB(1f, 64), half = MathF.ScaleB(1f, 63);

        var covariance = PopulationCovariance([large, -large, large, -large], [half, -half, half, -half]);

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

        Assert.Equal(5e-31f, PopulationCovariance(x, y));
        Assert.Equal(5e-31f, PopulationCovariance(y, x));
        Assert.Equal(5e-31f * 4f / 3f, SampleCovariance(x, y));
        Assert.Equal(1e-30f, LinearSlope(y, x));
        Assert.Equal(0f, LinearIntercept(y, x));

        var covarianceMatrix = MathBlockCatalog.Standard.Get("statistics.covariance-matrix");
        var overflowingMatrix = covarianceMatrix.Evaluate([MathBlockValue.Matrix(new MathBlockMatrix(4, 2, [
            1e38f, 0f,
            -1e38f, 0f,
            1e-30f, 1f,
            -1e-30f, -1f
        ]))]);
        Assert.False(overflowingMatrix.IsValid);

        var finiteMatrix = covarianceMatrix.Evaluate([MathBlockValue.Matrix(new MathBlockMatrix(4, 2, [
            1e18f, 0f,
            -1e18f, 0f,
            1e-30f, 1f,
            -1e-30f, -1f
        ]))]).AsMatrix();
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
        Assert.Equal(5e-31f, PopulationCovariance([1e20f, -1e20f, 1e-30f, -1e-30f], [0f, 0f, 1f, -1f]));

    /// <summary>
    /// Verifies the covariance and slopes of windows whose large pairs cancel, where the definition's own products lose bits.
    /// </summary>
    [Fact]
    public void PairStatisticsOfCancellingLargePairsKeepTheDefinitionsBits()
    {
        var (x, y) = CancellingPairs8();
        // 0x1.55f1b8p-122 and 0x1.2eb992p-112
        AssertBits(0x02AAF8DC, PopulationCovariance(x, y));
        AssertBits(0x07975CC9, LinearSlope(x, y));
        (x, y) = CancellingPairs60();
        // -0x1.630020p-116
        AssertBits(0x85B18010, LinearSlope(x, y));
    }

    private static void AssertBits(uint expected, float actual) => Assert.Equal(expected, BitConverter.SingleToUInt32Bits(actual));

    /// <summary>Large pairs that cancel exactly beside far smaller ones, which the definition, taking no shift, multiplies into subnormals.</summary>
    internal static (float[] X, float[] Y) CancellingPairs8()
    {
        // X = 0x1.80c6c8p-5, u = 0x1.a780fap-66, v = 0x1.7a14acp-57
        float X = F(0x3D406364), u = F(0x1ED3C07D), v = F(0x233D0A56);
        // Y = 0x1.7b5a3ep-8, s = 0x1.336052p-63, t = 0x1.cdb7fep-64
        float Y = F(0x3BBDAD1F), s = F(0x2019B029), t = F(0x1FE6DBFF);
        return ([X, -X, X, -X, u, -u, v, -v], [Y, Y, -Y, -Y, s, -s, t, -t]);
    }

    /// <summary>The same with rests that cancel too, followed by 52 zeros.</summary>
    internal static (float[] X, float[] Y) CancellingPairs60()
    {
        // X = 0x1.4da4fap-6, u = 0x1.27ac44p-57, v = 0x1.27b0e2p-57
        float X = F(0x3CA6D27D), u = F(0x2313D622), v = F(0x2313D871);
        // Y = 0x1.b8a1acp-7, s = 0x1.0512bep-55
        float Y = F(0x3C5C50D6), s = F(0x2402895F);
        return ([X, -X, X, -X, u, -u, v, -v, .. new float[52]], [Y, Y, -Y, -Y, s, -s, -s, s, .. new float[52]]);
    }

    private static float F(uint bits) => BitConverter.UInt32BitsToSingle(bits);

    /// <summary>The line through (0, -3e38) and (4, 3e38), and a tiny-x / huge-y line whose intercept stays in range.</summary>
    [Fact]
    public void SlopeAndInterceptOfLargeValuesAreFinite()
    {
        const float Large = 3e38f;

        Assert.Equal(Large / 2f, LinearSlope([0f, 4f], [-Large, Large]));
        Assert.Equal(-Large, LinearIntercept([0f, 4f], [-Large, Large]));
        Assert.Equal(1f, LinearSlope([0f, MathF.ScaleB(1f, -99)], [-MathF.ScaleB(1f, -100), MathF.ScaleB(1f, -100)]));
        Assert.Equal(-MathF.ScaleB(1f, 125), LinearIntercept(
            [MathF.ScaleB(1f, -100), MathF.ScaleB(1f, -99)],
            [MathF.ScaleB(1f, 125), 3f * MathF.ScaleB(1f, 125)]));
    }

    /// <summary>The sum of the weighted values and of the weighted squares is above the largest single.</summary>
    [Fact]
    public void WeightedMeanAndVarianceOfLargeValuesAreFinite()
    {
        var value = MathF.ScaleB(1f, 63);

        Assert.Equal(3e38f, WeightedMean([3e38f, 3e38f], [1f, 1f]));
        Assert.Equal(MathF.ScaleB(1f, 126), WeightedPopulationVariance([value, -value], [4f, 4f]));
        Assert.Equal(1e-30f, WeightedMean([3e38f, 1e-30f], [0f, 1f]));
    }

    /// <summary>The weighted variance of values and weights that are both large: 9 times the square of the values' factor, whatever the weights'.</summary>
    [Theory]
    [InlineData(1f, 1f)]
    [InlineData(5e12f, 5e12f)]
    [InlineData(1e18f, 1e30f)]
    [InlineData(1e18f, 8e37f)]
    public void WeightedVarianceOfLargeValuesAndWeightsIsFinite(float value, float weight)
    {
        var variance = WeightedPopulationVariance(
            [value, -2f * value, 3f * value, -4f * value], [weight, 2f * weight, 3f * weight, 4f * weight]);

        Assert.InRange(variance / (9f * value * value), 1f - 1e-6f, 1f + 1e-6f);
    }

    /// <summary>The distance between 3e38 and -3e38 is above the largest single, the energy distance is its root times the root of two.</summary>
    [Fact]
    public void EnergyDistanceOfLargeValuesIsFinite()
    {
        var distance = EnergyDistance([3e38f], [-3e38f]);

        Assert.Equal((float)Math.Sqrt(4d * 3e38f), distance);
    }

    /// <summary>A right triangle with legs of 1e30 has all three edges; the squares of its coordinates are above the largest single.</summary>
    [Theory]
    [InlineData(1e30f)]
    [InlineData(1e-30f)]
    public void DelaunayGraphOfExtremeCoordinatesHasTheTriangle(float leg)
    {
        var graph = MathBlockCatalog.Standard.Get("geometry.delaunay-graph")
            .Evaluate([MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(leg, 0f), new(0f, leg)]))])
            .AsGraph();

        Assert.Equal(3, graph.Count);
    }
}
