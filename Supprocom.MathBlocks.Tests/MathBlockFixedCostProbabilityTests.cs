using System.Globalization;
using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Contains the tests of the Poisson probability and distribution function, the regularized incomplete beta function, the
/// binomial coefficient and the ballot count at their fixed cost.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockFixedCostProbabilityTests
{
    // The reference values do not come from the methods under test. They were computed with Python's decimal module at 60
    // digits, on the 32-bit values of the arguments: the Poisson values as the sum of exp(-L) L^k / k! with ln k! from the
    // Stirling series, the beta values from the continued fraction of the function; binomial values are Python's math.comb.
    private const float Relative = 1e-5f;
    // The largest Int32 value representable without rounding in IEEE binary32 (2^31 - 128).
    private const int LargestFloatInt = 2_147_483_520;

    private static readonly MathBlockOperation PoissonPmfOperation = MathBlockCatalog.Standard.Get("probability.poisson-pmf");
    private static readonly MathBlockOperation PoissonCdfOperation = MathBlockCatalog.Standard.Get("probability.poisson-cdf");
    private static readonly MathBlockOperation IncompleteBetaOperation = MathBlockCatalog.Standard.Get("special.regularized-incomplete-beta");
    private static readonly MathBlockOperation BinomialCoefficientOperation = MathBlockCatalog.Standard.Get("combinatorics.binomial-coefficient");
    private static readonly MathBlockOperation BallotCountOperation = MathBlockCatalog.Standard.Get("combinatorics.ballot-count");

    private static MathBlockValue PoissonPmfValue(float rate, int count) =>
        PoissonPmfOperation.Evaluate(MathBlockValue.Scalar(rate), MathBlockValue.Scalar(count));

    private static MathBlockValue PoissonCdfValue(float rate, int count) =>
        PoissonCdfOperation.Evaluate(MathBlockValue.Scalar(rate), MathBlockValue.Scalar(count));

    private static MathBlockValue IncompleteBetaValue(float x, float left, float right) =>
        IncompleteBetaOperation.Evaluate(MathBlockValue.Scalar(x), MathBlockValue.Scalar(left), MathBlockValue.Scalar(right));

    private static MathBlockValue BinomialCoefficientValue(int n, int k) =>
        BinomialCoefficientOperation.Evaluate(MathBlockValue.Scalar(n), MathBlockValue.Scalar(k));

    private static MathBlockValue BallotCountValue(int leading, int trailing) =>
        BallotCountOperation.Evaluate(MathBlockValue.Scalar(leading), MathBlockValue.Scalar(trailing));

    private static void Near(double expected, float actual, string what)
    {
        var difference = System.Math.Abs(actual - expected);
        Assert.True(difference <= Relative * System.Math.Abs(expected), string.Create(CultureInfo.InvariantCulture, $"{what} = {actual:R}, expected {expected:R}."));
    }

    /// <summary>Verifies the Poisson probability and distribution function at small, middle, very large and edge arguments.</summary>
    [Theory]
    [InlineData(0f, 0, 1, 1)]
    [InlineData(0f, 15, 0, 1)]
    [InlineData(1e-30f, 0, 1, 1)]
    [InlineData(1e-30f, 1, 1.00000000317e-30, 1)]
    [InlineData(1f, 0, 0.367879441171, 0.367879441171)]
    [InlineData(1f, 1, 0.367879441171, 0.735758882343)]
    [InlineData(0.5f, 1, 0.303265329856, 0.909795989569)]
    [InlineData(15f, 15, 0.102435866665, 0.568089575609)]
    [InlineData(16f, 16, 0.0992175316222, 0.56596242301)]
    [InlineData(15f, 16, 0.096033624998, 0.664123200607)]
    [InlineData(16f, 15, 0.0992175316222, 0.466744891388)]
    [InlineData(3f, 15, 5.46305740401e-07, 0.99999987592)]
    [InlineData(40f, 16, 8.72089366952e-06, 1.41848743808e-05)]
    [InlineData(1f, 16, 1.75827145013e-14, 1)]
    [InlineData(100f, 100, 0.0398609968091, 0.52656219853)]
    [InlineData(110f, 90, 0.00603966520087, 0.0285680450157)]
    [InlineData(90f, 110, 0.00477809766079, 0.98225669419)]
    [InlineData(1000f, 1000, 0.0126146113487, 0.508409367169)]
    [InlineData(1000f, 900, 7.51695435213e-05, 0.000697767327796)]
    [InlineData(900f, 1000, 5.92695328542e-05, 0.999509367267)]
    [InlineData(1000000f, 1000000, 0.000398942247156, 0.500265961486)]
    [InlineData(999000f, 1000000, 0.000241890000374, 0.841586676426)]
    [InlineData(1001000f, 1000000, 0.000242051314236, 0.158897264946)]
    [InlineData(8388608f, 8388608, 0.000137741596177, 0.50009182773)]
    [InlineData(8380000f, 8388608, 1.65829636162e-06, 0.998526945289)]
    [InlineData(8397000f, 8388608, 2.07607740399e-06, 0.00188804803685)]
    [InlineData(5f, 0, 0.00673794699909, 0.00673794699909)]
    [InlineData(20f, 1, 4.12230724488e-08, 4.32842260712e-08)]
    [InlineData(100f, 15, 2.84480300834e-26, 3.34007636124e-26)]
    [InlineData(1e-30f, 15, 0, 1)]
    [InlineData(2f, 8388608, 0, 1)]
    public void ThePoissonValuesAreThoseOfTheReference(float rate, int count, double probability, double distribution)
    {
        Near(probability, PoissonPmfValue(rate, count).AsScalar(), "PoissonPmf");
        Near(distribution, PoissonCdfValue(rate, count).AsScalar(), "PoissonCdf");
    }

    /// <summary>Verifies the rows without a value, and the counts below 0, are invalid under the catalog domain.</summary>
    [Fact]
    public void ThePoissonRowsOutsideTheDomainKeepTheirValues()
    {
        Assert.False(PoissonCdfValue(0f, -1).IsValid);
        Assert.False(PoissonCdfValue(1f, -1).IsValid);
        Assert.False(PoissonPmfValue(0f, -1).IsValid);
        Assert.False(PoissonPmfValue(1f, -1).IsValid);
        foreach (var rate in new[] { -1f, float.PositiveInfinity, float.NaN })
        {
            Assert.False(PoissonPmfValue(rate, 3).IsValid);
            Assert.False(PoissonCdfValue(rate, LargestFloatInt).IsValid);
        }

        Assert.True(PoissonCdfValue(2147483648f, LargestFloatInt).IsValid);
    }

    /// <summary>Verifies the incomplete beta function for shapes from 0.01 to 1e6, with x at small values, near 1 and near the mean.</summary>
    [Theory]
    [InlineData(0.300000012f, 0.00999999978f, 0.00999999978f, 0.495823613974)]
    [InlineData(0.5f, 0.00999999978f, 1f, 0.993092495591)]
    [InlineData(0.99000001f, 0.00999999978f, 1f, 0.99989950179)]
    [InlineData(0.300000012f, 1f, 0.00999999978f, 0.00356039623464)]
    [InlineData(0.5f, 0.00999999978f, 1000000f, 1)]
    [InlineData(9.99999997e-07f, 0.00999999978f, 1000000f, 0.997783765436)]
    [InlineData(0.999998987f, 1000000f, 0.00999999978f, 0.00216774724869)]
    [InlineData(9.99999997e-07f, 1f, 1000000f, 0.63212074184)]
    [InlineData(0.999998987f, 1000000f, 1f, 0.363026489137)]
    [InlineData(0.5f, 1000000f, 1000000f, 0.5)]
    [InlineData(0.499900013f, 1000000f, 1000000f, 0.388663037611)]
    [InlineData(0.500999987f, 1000000f, 1000000f, 0.997660884501)]
    [InlineData(0.5f, 2f, 3f, 0.6875)]
    [InlineData(0.400000006f, 2f, 3f, 0.5248000103)]
    [InlineData(0.899999976f, 2f, 3f, 0.996299997425)]
    [InlineData(0.5f, 0.5f, 0.5f, 0.5)]
    [InlineData(0.100000001f, 10f, 20f, 0.000332596074864)]
    [InlineData(0.333333343f, 10f, 20f, 0.517250608959)]
    [InlineData(0.600000024f, 30f, 20f, 0.492299936907)]
    [InlineData(1.00000001e-07f, 2f, 2f, 2.99999987012e-14)]
    [InlineData(0.999999881f, 2f, 2f, 1)]
    [InlineData(0.666999996f, 1f, 0.5f, 0.422938474431)]
    [InlineData(0.25f, 1000f, 3000f, 0.502427980892)]
    [InlineData(0.200000003f, 1000f, 3000f, 8.06972407696e-15)]
    public void TheBetaValuesAreThoseOfTheReference(float x, float left, float right, double expected) =>
        Near(expected, IncompleteBetaValue(x, left, right).AsScalar(), "I_x(a, b)");

    /// <summary>Verifies I_x(1, 1) = x and I_x(1, b) = 1 - (1 - x)^b, also at the mean 1 / (1 + b).</summary>
    [Theory]
    [InlineData(1f)]
    [InlineData(0.01f)]
    [InlineData(0.5f)]
    [InlineData(2f)]
    [InlineData(3f)]
    [InlineData(10f)]
    [InlineData(300f)]
    public void TheBetaWithAFirstShapeOfOneIsItsClosedForm(float right)
    {
        foreach (var x in new[] { 0.1f, 0.5f, 0.667f, 0.999f, 1f / (1f + right) })
        {
            var expected = right == 1f ? x : 1d - System.Math.Pow(1d - x, right);
            Near(expected, IncompleteBetaValue(x, 1f, right).AsScalar(), string.Create(CultureInfo.InvariantCulture, $"I_{x:R}(1, {right:R})"));
        }
    }

    /// <summary>Verifies the ends of the range, and that a row outside the domain has no value.</summary>
    [Fact]
    public void TheBetaEndsAreExact()
    {
        foreach (var shape in new[] { 0.01f, 1f, 1e6f })
        {
            Assert.Equal(0f, IncompleteBetaValue(0f, shape, 2f).AsScalar());
            Assert.Equal(1f, IncompleteBetaValue(1f, shape, 2f).AsScalar());
        }

        Assert.False(IncompleteBetaValue(-0.5f, 2f, 2f).IsValid);
        Assert.False(IncompleteBetaValue(1.5f, 2f, 2f).IsValid);
        Assert.False(IncompleteBetaValue(0.5f, 0f, 2f).IsValid);
        Assert.False(IncompleteBetaValue(0.5f, 2f, -1f).IsValid);
    }

    // C(n, k) in integers: after step i the value is C(n - k + i, i), so each division is exact.
    private static BigInteger Exact(long n, int k)
    {
        var result = BigInteger.One;
        for (var index = 1; index <= k; index++)
            result = result * (n - k + index) / index;
        return result;
    }

    /// <summary>Verifies every binomial coefficient below 2^23, over every n to 6000 and a sample of large n, is the whole number itself.</summary>
    [Fact]
    public void BinomialCoefficientsBelowTwoToThe23AreExact()
    {
        var bound = new BigInteger(1 << 23);
        var sizes = Enumerable.Range(0, 6001).Concat([65_536, 1_000_000, 8_388_607]);
        var compared = 0;
        foreach (var n in sizes)
        {
            var value = BigInteger.One;
            for (var k = 0; k <= n / 2 && value < bound; k++)
            {
                Assert.Equal((float)(int)value, BinomialCoefficientValue(n, k).AsScalar());
                Assert.Equal((float)(int)value, BinomialCoefficientValue(n, n - k).AsScalar());
                compared++;
                value = value * (n - k) / (k + 1);
            }
        }

        Assert.True(compared > 10_000);
    }

    /// <summary>Verifies larger coefficients within 5e-7, about four units in the last place, up to the largest finite ones.</summary>
    [Theory]
    [InlineData(40, 20)]
    [InlineData(100, 50)]
    [InlineData(108, 50)]
    [InlineData(129, 64)]
    [InlineData(131, 65)]
    [InlineData(200, 26)]
    [InlineData(1_000, 17)]
    [InlineData(4_096, 11)]
    [InlineData(1_000_000, 7)]
    [InlineData(1_000_000_000, 4)]
    [InlineData(LargestFloatInt, 4)]
    public void LargeBinomialCoefficientsAreWithinFourUnits(int n, int k)
    {
        var exact = (double)Exact(n, k);
        var actual = BinomialCoefficientValue(n, k).AsScalar();
        Assert.True(System.Math.Abs(actual - exact) <= 5e-7 * exact, string.Create(CultureInfo.InvariantCulture, $"C({n}, {k}) = {actual:R}, expected {exact:R}."));
    }

    /// <summary>Verifies a coefficient above the largest float is invalid, and a pair outside 0 &lt;= k &lt;= n gives 0.</summary>
    [Fact]
    public void BinomialCoefficientsBeyondTheFloatsAreInfinite()
    {
        foreach (var (n, k) in new[] { (132, 66), (200, 100), (1_000_000, 8), (1_000_000, 1_000), (LargestFloatInt, 5), (LargestFloatInt, 1 << 30) })
            Assert.False(BinomialCoefficientValue(n, k).IsValid);
        Assert.Equal(0f, BinomialCoefficientValue(10, -1).AsScalar());
        Assert.Equal(0f, BinomialCoefficientValue(10, 11).AsScalar());
        Assert.Equal(1f, BinomialCoefficientValue(0, 0).AsScalar());
        Assert.Equal(1f, BinomialCoefficientValue(1_000_000, 0).AsScalar());
    }

    /// <summary>Verifies every ballot count below 2^23 is the whole number itself, and larger ones are close, with the sum of the counts in 64 bits.</summary>
    [Fact]
    public void BallotCountsBelowTwoToThe23AreExact()
    {
        var bound = new BigInteger(1 << 23);
        var compared = 0;
        for (var trailing = 0; trailing <= 40; trailing++)
        {
            foreach (var leading in Enumerable.Range(trailing + 1, 200).Concat([1_000_000, 8_000_000]))
            {
                var exact = Exact((long)leading + trailing, trailing) * (leading - trailing) / (leading + trailing);
                var actual = BallotCountValue(leading, trailing).AsScalar();
                if (exact < bound)
                {
                    Assert.Equal((float)(int)exact, actual);
                    compared++;
                }
                else if (exact < new BigInteger(1e37f))
                {
                    Assert.True(System.Math.Abs(actual - (double)exact) <= 1e-6 * (double)exact, $"BallotCount({leading}, {trailing}) = {actual}.");
                }
            }
        }

        Assert.True(compared > 1000);
        Assert.Equal(2_000_000_000f, BallotCountValue(2_000_000_000, 1).AsScalar());
        Assert.False(BallotCountValue(LargestFloatInt, 1000).IsValid);
    }

    /// <summary>Verifies the device gives the CoreCLR bits for the elementwise forms of the five operations.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData("elementwise.probability.poisson-pmf@1", 2)]
    [InlineData("elementwise.probability.poisson-cdf@1", 2)]
    [InlineData("elementwise.special.regularized-incomplete-beta@1", 3)]
    [InlineData("elementwise.combinatorics.binomial-coefficient@1", 2)]
    [InlineData("elementwise.combinatorics.ballot-count@1", 2)]
    public void CUDAMatchesCoreCLR(string identity, int arity)
    {
        ArgumentException.ThrowIfNullOrEmpty(identity);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        float[] values = [-1f, 0f, 1e-30f, 0.01f, 0.25f, 0.5f, 0.667f, 0.999f, 1f, 2f, 15f, 16f, 17f, 64f, 65f, 130f, 1000f, 1e6f, 8388608f];
        var rows = arity == 2 ? values.Length * values.Length : values.Length * values.Length * values.Length;
        var arguments = new float[arity][];
        for (var argument = 0; argument < arity; argument++)
        {
            arguments[argument] = new float[rows];
            for (int row = 0, step = (int)System.Math.Pow(values.Length, argument); row < rows; row++)
                arguments[argument][row] = values[row / step % values.Length];
        }

        MathBlockValue[] inputValues = [.. arguments.Select(column => MathBlockValue.Vector(column)), MathBlockValue.Scalar(-2f)];
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, inputValues);

        var coreclr = MathBlocksCoreCLRWorker.Shared.Execute(program, inputs)["result"];
        using var compiled = new MathBlocksCUDAWorker().CompileWithOptions(program, MathBlocksCudaOptions.Default, inputs);
        var cuda = compiled.Execute(inputs)["result"];

        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda), $"{identity}: the device differs from CoreCLR.");
    }
}
