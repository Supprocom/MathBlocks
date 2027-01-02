using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowKernelTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the reduction and order-statistic window kernels (sum, mean, l1-norm, geometric-mean,
/// interquartile-range, median-absolute-deviation) against the direct lift, bit for bit on values and validity.
/// </summary>
public sealed class MathBlockWindowReductionKernelTests
{
    private const float Sentinel = -98_765.25f;

    private static readonly Func<float, float> NaturalLogarithmKernel =
        (Func<float, float>)typeof(MathBlockOperation)
            .GetProperty("RowUnaryKernel", BindingFlags.NonPublic | BindingFlags.Instance)!
            .GetValue(MathBlockCatalog.Standard.Get("scalar.natural-logarithm"))!;

    private static readonly Type VectorMathType =
        typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockVectorMath", throwOnError: true)!;

    private static readonly Type StatisticsType =
        typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockStatistics", throwOnError: true)!;

    private static readonly Func<IReadOnlyList<float>, float[]> SortRaw =
        VectorMathType
            .GetMethod("Sort", BindingFlags.Public | BindingFlags.Static, [typeof(IReadOnlyList<float>)])!
            .CreateDelegate<Func<IReadOnlyList<float>, float[]>>();

    private static readonly Func<IReadOnlyList<float>, float, float> QuantileRaw =
        VectorMathType
            .GetMethod("Quantile", BindingFlags.Public | BindingFlags.Static, [typeof(IReadOnlyList<float>), typeof(float)])!
            .CreateDelegate<Func<IReadOnlyList<float>, float, float>>();

    private static readonly Func<IReadOnlyList<float>, float> MedianRaw =
        VectorMathType
            .GetMethod("Median", BindingFlags.Public | BindingFlags.Static, [typeof(IReadOnlyList<float>)])!
            .CreateDelegate<Func<IReadOnlyList<float>, float>>();

    private static readonly Func<IReadOnlyList<float>, float> InterquartileRangeRaw =
        StatisticsType
            .GetMethod("InterquartileRange", BindingFlags.Public | BindingFlags.Static, [typeof(IReadOnlyList<float>)])!
            .CreateDelegate<Func<IReadOnlyList<float>, float>>();

    private static readonly Func<IReadOnlyList<float>, float> MedianAbsoluteDeviationRaw =
        StatisticsType
            .GetMethod("MedianAbsoluteDeviation", BindingFlags.Public | BindingFlags.Static, [typeof(IReadOnlyList<float>)])!
            .CreateDelegate<Func<IReadOnlyList<float>, float>>();

    private static readonly string[] Sources =
    [
        "vector.sum", "vector.mean", "vector.l1-norm", "vector.geometric-mean", "statistics.interquartile-range",
        "statistics.median-absolute-deviation"
    ];

    /// <summary>Gets the sources whose forms gain a kernel from this group.</summary>
    public static TheoryData<string> ReductionSources => [.. Sources];

    /// <summary>Verifies the six sources are all registered in the shared list of kernel sources.</summary>
    [Fact]
    public void TheSourcesAreInTheSharedKernelList()
    {
        foreach (var source in Sources)
            Assert.Contains(source, NewKernelSources, StringComparer.Ordinal);
    }

    /// <summary>
    /// Verifies sums, means and l1-norms of values near the float maximum: windows whose partial sums overflow give
    /// the same invalid rows and the same finite rows as the lift.
    /// </summary>
    [Theory]
    [InlineData("vector.sum")]
    [InlineData("vector.mean")]
    [InlineData("vector.l1-norm")]
    public void OverflowScaleSumsEqualTheDirectLift(string source)
    {
        var series = new float[400];
        for (var row = 0; row < series.Length; row++)
            series[row] = (row % 7) switch
            {
                0 or 1 => 3.4e38f,
                2 => -3.4e38f,
                3 => 1.7e38f,
                4 => -1.7e38f,
                5 => 1e-30f,
                _ => -3e38f
            };
        var failures = DifferentialFailures(source, [("overflow-pattern", series)], [1, 2, 3, 4, 5, 7, 8, 21, 400, 401], []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies the geometric mean of windows with zeros and negatives (logarithm -infinity and NaN) is the lift's,
    /// valid or invalid, on every row.
    /// </summary>
    [Fact]
    public void GeometricMeanWithZerosAndNegativesEqualsTheDirectLift()
    {
        var random = new Random(31);
        float[] pool = [0f, -0f, -1f, 1f, 2f, 0.5f, 1e-30f, 3e38f, 1e-45f];
        var mixed = new float[600];
        for (var row = 0; row < mixed.Length; row++)
            mixed[row] = random.Next(10) == 0 ? pool[random.Next(pool.Length)] : 0.25f + random.NextSingle() * 8f;
        var zeros = new float[600];
        for (var row = 0; row < zeros.Length; row++)
            zeros[row] = row % 11 == 0 ? 0f : 1.5f;
        var negatives = new float[600];
        for (var row = 0; row < negatives.Length; row++)
            negatives[row] = row % 13 == 0 ? -2f : 1.5f;
        var failures = DifferentialFailures(
            "vector.geometric-mean",
            [("mixed", mixed), ("sparse-zeros", zeros), ("sparse-negatives", negatives)],
            [1, 2, 3, 5, 8, 11, 13, 21, 89, 600, 601],
            []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Verifies the natural logarithm of NaN, infinities, zero and negatives, which the geometric mean relies on.</summary>
    [Fact]
    public void NaturalLogarithmOfNonfiniteZeroAndNegativeValuesDoesNotThrow()
    {
        Assert.True(float.IsNegativeInfinity(NaturalLogarithmKernel(0f)));
        Assert.True(float.IsNegativeInfinity(NaturalLogarithmKernel(-0f)));
        Assert.True(float.IsNaN(NaturalLogarithmKernel(-1f)));
        Assert.True(float.IsNaN(NaturalLogarithmKernel(float.NaN)));
        Assert.True(float.IsNaN(NaturalLogarithmKernel(float.NegativeInfinity)));
        Assert.True(float.IsPositiveInfinity(NaturalLogarithmKernel(float.PositiveInfinity)));
    }

    /// <summary>
    /// Verifies interquartile-range and median-absolute-deviation on ties and signed zeros, where the stable sort
    /// order of equal elements is observable.
    /// </summary>
    [Theory]
    [InlineData("statistics.interquartile-range")]
    [InlineData("statistics.median-absolute-deviation")]
    public void TiesAndSignedZerosEqualTheDirectLift(string source)
    {
        var random = new Random(77);
        float[] zeros = [-0f, 0f, -0f, 0f, 1f, -1f];
        var signed = new float[500];
        for (var row = 0; row < signed.Length; row++)
            signed[row] = zeros[random.Next(zeros.Length)];
        var plateaus = new float[500];
        for (var row = 0; row < plateaus.Length; row++)
            plateaus[row] = row / 9 % 2 == 0 ? 3f : -0f;
        var halves = new float[500];
        for (var row = 0; row < halves.Length; row++)
            halves[row] = random.Next(4) * 0.5f - 0.5f;
        var failures = DifferentialFailures(
            source,
            [("signed-zeros-ties", signed), ("plateaus", plateaus), ("half-steps", halves)],
            [1, 2, 3, 4, 5, 8, 9, 13, 21, 34, 89, 500, 501],
            []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies the public Quantile, Median and the two statistics still give what a direct sort and pick gives,
    /// through the shared helpers, on ties and signed zeros.
    /// </summary>
    [Fact]
    public void PublicQuantileAndMedianKeepTheirBits()
    {
        float[] values = [0f, -0f, 2f, 2f, -0f, 1f, 0f];
        var vector = MathBlockValue.Vector(values);
        var quantile = MathBlockCatalog.Standard.Get("vector.quantile");
        // The stable sort keeps the zeros in input order (+0, -0, -0, +0), so sorted position 3 is +0.
        var sorted = MathBlockCatalog.Standard.Get("vector.sort").Evaluate([vector]).AsVector();
        var median = MathBlockCatalog.Standard.Get("vector.median").Evaluate([vector]).AsScalar();

        Assert.Equal(0, BitConverter.SingleToInt32Bits(sorted[3]));
        Assert.Equal(0, BitConverter.SingleToInt32Bits(median));
        Assert.Equal(
            BitConverter.SingleToInt32Bits(quantile.Evaluate([vector, MathBlockValue.Scalar(0.5f)]).AsScalar()),
            BitConverter.SingleToInt32Bits(median));
        Assert.Equal(
            BitConverter.SingleToInt32Bits(
                quantile.Evaluate([vector, MathBlockValue.Scalar(0.75f)]).AsScalar() -
                quantile.Evaluate([vector, MathBlockValue.Scalar(0.25f)]).AsScalar()),
            BitConverter.SingleToInt32Bits(MathBlockCatalog.Standard.Get("statistics.interquartile-range").Evaluate([vector]).AsScalar()));
    }

    /// <summary>
    /// Verifies a NaN, +infinity or -infinity at the first, a middle or the last position of a window cannot enter a
    /// series through the public API (an ArgumentException), and that an invalid series, the only way such a value
    /// can reach a form, gives the whole result invalid exactly as the direct lift does, before any kernel runs.
    /// </summary>
    [Theory]
    [MemberData(nameof(ReductionSources))]
    public void NonfiniteElementsCannotEnterASeriesAndAnInvalidSeriesEqualsTheLift(string source)
    {
        const int width = 5;
        foreach (var nonfinite in new[] { float.NaN, float.PositiveInfinity, float.NegativeInfinity })
        {
            foreach (var position in new[] { 4, 6, 8 })
            {
                var series = new float[12];
                for (var row = 0; row < series.Length; row++)
                    series[row] = 1f + row;
                series[position] = nonfinite;
                Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(series));
            }
        }

        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "The vector result contains a nonfinite value.");
        foreach (var fill in new[] { Sentinel, 0f })
        {
            var inputs = new[] { invalid, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill) };
            var actual = Form(source).Evaluate(inputs);
            Assert.False(actual.IsValid);
            var difference = Difference(DirectForm(source).Evaluate(inputs), actual);
            Assert.True(difference is null, $"{source}: {difference}");
        }

        foreach (var fill in new[] { Sentinel, 0f })
        {
            var contractDifference = ContractDifference(source, invalid, width, fill, 12);
            Assert.True(contractDifference is null, $"{source}: {contractDifference}");
        }

        var validityInputs = new[] { invalid, MathBlockValue.Scalar(width) };
        var validity = Validity(source).Evaluate(validityInputs);
        Assert.False(validity.IsValid);
        var validityDifference = Difference(DirectValidity(source).Evaluate(validityInputs), validity);
        Assert.True(validityDifference is null, $"{source}: {validityDifference}");
    }

    /// <summary>
    /// Verifies the sort's comparer cannot throw on NaN or infinities (it returns 0 for any pair with a NaN, so it
    /// is not a total order, but the merge sort only branches on it), so the quantile statistics return a value.
    /// </summary>
    [Fact]
    public void SortAndQuantileDoNotThrowOnNonfiniteValues()
    {
        float[] values = [3f, float.NaN, float.PositiveInfinity, -1f, float.NegativeInfinity, float.NaN, 0f];

        Assert.Equal(values.Length, SortRaw(values).Length);
        _ = QuantileRaw(values, 0.25f);
        _ = MedianRaw(values);
        _ = InterquartileRangeRaw(values);
        _ = MedianAbsoluteDeviationRaw(values);
    }
}
