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
    private const int FullScaleLength = 864_000;

    private static readonly string[] Sources =
    [
        "vector.sum", "vector.mean", "vector.l1-norm", "vector.geometric-mean", "statistics.interquartile-range",
        "statistics.median-absolute-deviation"
    ];

    /// <summary>Gets the sources whose forms gain a kernel from this group.</summary>
    public static TheoryData<string> ReductionSources => [.. Sources];

    /// <summary>
    /// Verifies the form and its validity sibling equal the direct lift on every row for every series, width, fill
    /// and length of the proof matrix.
    /// </summary>
    [Theory]
    [MemberData(nameof(ReductionSources))]
    public void RowsEqualTheDirectLiftBitForBit(string source)
    {
        var failures = DifferentialMatrix(source, []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Verifies the six sources are all registered in the shared list of kernel sources.</summary>
    [Fact]
    public void TheSourcesAreInTheSharedKernelList()
    {
        foreach (var source in Sources)
            Assert.Contains(source, NewKernelSources);
    }

    /// <summary>
    /// Verifies the rows equal the direct lift at 864,000 rows and widths 2, 21 and 89 on the random, ties and
    /// overflow-scale series.
    /// </summary>
    [Theory]
    [MemberData(nameof(ReductionSources))]
    [Trait("Category", "WindowFullScale")]
    public void FullScaleRowsEqualTheDirectLiftBitForBit(string source)
    {
        var failures = new List<string>();
        var wanted = new[] { "ties", "random", "overflow-scale", "negatives-and-zeros" };
        foreach (var item in CreateSeries(FullScaleLength, 864_000).Where(item => wanted.Contains(item.Name)))
        {
            failures.AddRange(DifferentialFailures(source, [item], [2, 21, 89], []));
            if (failures.Count >= 40)
                break;
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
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
        Assert.True(float.IsNegativeInfinity(MathBlockScalar.NaturalLogarithm(0f)));
        Assert.True(float.IsNegativeInfinity(MathBlockScalar.NaturalLogarithm(-0f)));
        Assert.True(float.IsNaN(MathBlockScalar.NaturalLogarithm(-1f)));
        Assert.True(float.IsNaN(MathBlockScalar.NaturalLogarithm(float.NaN)));
        Assert.True(float.IsNaN(MathBlockScalar.NaturalLogarithm(float.NegativeInfinity)));
        Assert.True(float.IsPositiveInfinity(MathBlockScalar.NaturalLogarithm(float.PositiveInfinity)));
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
        // The stable sort keeps the zeros in input order (+0, -0, -0, +0), so sorted position 3 is +0.
        var sorted = MathBlockVectorMath.Sort(values);

        Assert.Equal(0, BitConverter.SingleToInt32Bits(sorted[3]));
        Assert.Equal(0, BitConverter.SingleToInt32Bits(MathBlockVectorMath.Median(values)));
        Assert.Equal(
            BitConverter.SingleToInt32Bits(MathBlockVectorMath.Quantile(values, 0.5f)),
            BitConverter.SingleToInt32Bits(MathBlockVectorMath.Median(values)));
        Assert.Equal(
            BitConverter.SingleToInt32Bits(MathBlockVectorMath.Quantile(values, 0.75f) - MathBlockVectorMath.Quantile(values, 0.25f)),
            BitConverter.SingleToInt32Bits(MathBlockStatistics.InterquartileRange(values)));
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
    /// Verifies a sample of the regular cases through the contract's list, options and span overloads equals the same
    /// overloads on the form without its kernel, bit for bit.
    /// </summary>
    [Theory]
    [MemberData(nameof(ReductionSources))]
    public void ContractOverloadsEqualTheFormWithoutItsKernel(string source)
    {
        var failures = new List<string>();
        foreach (var (name, series) in CreateSeries(300, 17))
        {
            foreach (var width in new[] { 1, 3, 21, 300, 301 })
            {
                var difference = ContractDifference(source, MathBlockValue.Vector(series), width, Sentinel, series.Length);
                if (difference is not null)
                    failures.Add($"{source} {name} w={width}: {difference}");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    // Compares the list, options and span overloads of the form's contract with the same overloads of a contract
    // over the form without its kernel. Returns the first difference or null.
    private static string? ContractDifference(string source, MathBlockValue series, int width, float fill, int rows)
    {
        var identity = $"window.{source}@1";
        var kernelContract = MathBlockCudaDeviceModule.GetOperation(identity);
        var constructor = Assert.Single(
            typeof(MathBlockCudaOperationContract).GetConstructors(BindingFlags.Instance | BindingFlags.NonPublic));
        var directContract = Assert.IsType<MathBlockCudaOperationContract>(constructor.Invoke(
            [
                DirectForm(source),
                kernelContract.Family,
                kernelContract.Opcode,
                kernelContract.NativeBlockSize,
                MathBlockCudaDeviceModule.SourceFingerprint
            ]));
        MathBlockValue[] inputs = [series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)];

        var list = Difference(directContract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs), kernelContract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs));
        if (list is not null)
            return $"list overload {list}";
        var options = Difference(
            directContract.EvaluateCoreCLR(inputs, MathBlockDomainOptions.Default),
            kernelContract.EvaluateCoreCLR(inputs, MathBlockDomainOptions.Default));
        if (options is not null)
            return $"options overload {options}";

        var expectedRows = new float[rows];
        var actualRows = new float[rows];
        var expected = directContract.EvaluateCoreCLR(inputs, expectedRows, MathBlockDomainOptions.Default);
        var actual = kernelContract.EvaluateCoreCLR(inputs, actualRows, MathBlockDomainOptions.Default);
        if (expected != actual)
            return $"span overload {actual}, expected {expected}";
        if (expected.IsValid)
        {
            for (var row = 0; row < expected.Rows; row++)
                if (BitConverter.SingleToInt32Bits(expectedRows[row]) != BitConverter.SingleToInt32Bits(actualRows[row]))
                    return $"span overload row {row}: {actualRows[row]}, expected {expectedRows[row]}";
        }

        return null;
    }

    /// <summary>
    /// Verifies the sort's comparer cannot throw on NaN or infinities (it returns 0 for any pair with a NaN, so it
    /// is not a total order, but the merge sort only branches on it), so the quantile statistics return a value.
    /// </summary>
    [Fact]
    public void SortAndQuantileDoNotThrowOnNonfiniteValues()
    {
        float[] values = [3f, float.NaN, float.PositiveInfinity, -1f, float.NegativeInfinity, float.NaN, 0f];

        Assert.Equal(values.Length, MathBlockVectorMath.Sort(values).Length);
        _ = MathBlockVectorMath.Quantile(values, 0.25f);
        _ = MathBlockVectorMath.Median(values);
        _ = MathBlockStatistics.InterquartileRange(values);
        _ = MathBlockStatistics.MedianAbsoluteDeviation(values);
    }
}
