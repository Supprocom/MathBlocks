using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowKernelTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies each 0.7.2 window slice kernel equals the direct lift (the form without its kernel) bit for bit on
/// every row, values and validity, for every series, width, fill and length of the proof matrix.
/// </summary>
public sealed class MathBlockWindowKernelDifferentialTests
{
    // The sources of the moments and norms group.
    private static readonly string[] MomentSources =
    [
        "statistics.root-mean-square",
        "vector.l2-norm",
        "statistics.population-standard-deviation",
        "statistics.sample-standard-deviation",
        "statistics.population-skewness",
        "statistics.population-excess-kurtosis"
    ];

    private static readonly int[] FullScaleWidths = [2, 21, 89];

    private static readonly string[] FullScaleSeries = ["random", "runs", "overflow-scale", "constant-blocks"];

    /// <summary>Gets the sources of every new kernel.</summary>
    public static TheoryData<string> Sources => [.. NewKernelSourcesOrPlaceholder];

    /// <summary>Gets the sources of the moments and norms kernels.</summary>
    public static TheoryData<string> Moments => [.. MomentSources];

    /// <summary>Verifies the kernel form and its sibling equal the direct lift on every series, width, fill and length.</summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void KernelRowsEqualTheDirectLiftBitForBit(string source)
    {
        if (IsPlaceholder(source))
            return;

        var failures = DifferentialMatrix(source, []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Verifies the kernel rows equal the direct lift at 864,000 rows and widths 2, 21 and 89.</summary>
    [Fact]
    [Trait("Category", "WindowFullScale")]
    public void KernelRowsEqualTheDirectLiftAtFullScale()
    {
        var failures = new List<string>();
        var series = CreateSeries(FullScaleLength, 20_261_204)
            .Where(item => FullScaleSeries.Contains(item.Name, StringComparer.Ordinal))
            .ToArray();
        foreach (var source in NewKernelSources)
        {
            failures.AddRange(DifferentialFailures(source, series, FullScaleWidths, []));
            if (failures.Count >= 40)
                break;
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies the cases the generic series can miss: constant windows (zero variance), width 1, and sums of
    /// squares that overflow the float range, each at every width, against the direct lift.
    /// </summary>
    [Theory]
    [MemberData(nameof(Moments))]
    public void ConstantWidthOneAndOverflowCasesEqualTheDirectLift(string source)
    {
        const int count = 300;
        var constant = new float[count];
        Array.Fill(constant, 7.5f);
        var large = new float[count];
        for (var row = 0; row < count; row++)
            large[row] = (row % 3 == 0 ? -1f : 1f) * (1e19f + row * 1e17f);
        var huge = new float[count];
        Array.Fill(huge, 3.4e38f);
        var mixed = new float[count];
        for (var row = 0; row < count; row++)
            mixed[row] = row % 11 == 0 ? 3e38f : row % 11 == 1 ? -3e38f : 1e-3f * row;
        (string, float[])[] series =
            [("constant-7.5", constant), ("large-squares", large), ("max-values", huge), ("mixed-scale", mixed)];
        int[] widths = [1, 2, 3, 4, 7, 16, 100, count, count + 1];

        var failures = DifferentialFailures(source, series, widths, []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Verifies width 1 of the sample standard deviation gives an invalid row everywhere, as the lift does.</summary>
    [Fact]
    public void SampleStandardDeviationWidthOneIsInvalidOnEveryRow()
    {
        var x = MathBlockValue.Vector([1f, 2f, 4f, 3f]);
        var inputs = FormInputs([x], 1, MathBlockValue.Scalar(-5f));
        var result = Form("statistics.sample-standard-deviation").Evaluate(inputs);

        Assert.Null(Difference(DirectForm("statistics.sample-standard-deviation").Evaluate(inputs), result));
        Assert.Equal([-5f, -5f, -5f, -5f], result.AsVector().ToArray());
        var validity = Validity("statistics.sample-standard-deviation").Evaluate(ValidityInputs([x], 1));
        Assert.Equal([false, false, false, false], validity.AsBooleanVector().ToArray());
    }

    /// <summary>
    /// A valid vector cannot hold a NaN or an infinity: MathBlockVector's constructor (MathBlockVector.cs:17) throws
    /// for one, at the first, a middle or the last position. So a non-finite window cannot reach a kernel through the
    /// public API; the way such input arrives is an invalid series value, which makes the whole result invalid before
    /// the rows run. This verifies both, and that the kernel form equals the direct lift for the invalid series.
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void NonfiniteSeriesAreRejectedAndInvalidSeriesGiveTheLiftsResult(string source)
    {
        if (IsPlaceholder(source))
            return;

        foreach (var nonfinite in new[] { float.NaN, float.PositiveInfinity, float.NegativeInfinity })
        {
            foreach (var position in new[] { 0, 4, 8 })
            {
                var values = new float[9];
                Array.Fill(values, 1.5f);
                values[position] = nonfinite;
                Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(values));
            }
        }

        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "upstream");
        foreach (var width in new[] { 1f, 3f })
        {
            foreach (var fill in new[] { 0f, float.NaN })
            {
                var inputs = new[] { invalid, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill) };
                var direct = DirectForm(source).Evaluate(inputs);
                Assert.False(direct.IsValid);
                Assert.Null(Difference(direct, Form(source).Evaluate(inputs)));
            }

            var validityInputs = new[] { invalid, MathBlockValue.Scalar(width) };
            var directValidity = DirectValidity(source).Evaluate(validityInputs);
            Assert.False(directValidity.IsValid);
            Assert.Null(Difference(directValidity, Validity(source).Evaluate(validityInputs)));
        }
    }

    /// <summary>
    /// Verifies the contract's CoreCLR overloads (positional, list, list with options and the span overload) give the
    /// same result for the kernel form as for the direct lift wrapped in a contract of its own, on a regular series,
    /// on width 1, on a width longer than the series and on an invalid series (the only way non-finite input arrives).
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void ContractOverloadsEqualTheDirectLift(string source)
    {
        if (IsPlaceholder(source))
            return;

        var kernelContract = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1");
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
        var random = new Random(20_261_205);
        var values = new float[200];
        for (var row = 0; row < values.Length; row++)
            values[row] = row % 20 < 8 ? 2.5f : random.NextSingle() * 6f - 3f;
        var series = MathBlockValue.Vector(values);
        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "upstream");
        var options = MathBlockDomainOptions.Default;

        foreach (var input in new[] { series, invalid })
        {
            foreach (var width in new[] { 1f, 5f, 8f, 200f, 201f })
            {
                MathBlockValue[] inputs = [input, MathBlockValue.Scalar(width), MathBlockValue.Scalar(-7f)];
                var where = $"{source} w={width} valid={input.IsValid}";
                var expected = directContract.EvaluateCoreCLR(inputs);
                Assert.True(Difference(expected, kernelContract.EvaluateCoreCLR(inputs)) is null, where + " params");
                Assert.True(
                    Difference(
                        directContract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs),
                        kernelContract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs)) is null,
                    where + " list");
                Assert.True(
                    Difference(
                        directContract.EvaluateCoreCLR(inputs, options),
                        kernelContract.EvaluateCoreCLR(inputs, options)) is null,
                    where + " options");

                var directOutput = new float[values.Length];
                var kernelOutput = new float[values.Length];
                var directEvaluation = directContract.EvaluateCoreCLR(inputs.AsSpan(), directOutput, options);
                var kernelEvaluation = kernelContract.EvaluateCoreCLR(inputs.AsSpan(), kernelOutput, options);
                Assert.True(directEvaluation == kernelEvaluation, where + " span evaluation");
                if (directEvaluation.IsValid)
                {
                    for (var row = 0; row < directEvaluation.Rows; row++)
                        Assert.True(
                            BitConverter.SingleToInt32Bits(directOutput[row]) == BitConverter.SingleToInt32Bits(kernelOutput[row]),
                            $"{where} span row {row}");
                }
            }
        }
    }
}
