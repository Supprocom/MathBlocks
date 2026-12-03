using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowKernelTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the CPU kernels of the path and information window forms against the direct lift, bit for bit on every
/// row, in value and validity.
/// </summary>
public sealed class MathBlockWindowPathInformationKernelTests
{
    private const float Sentinel = 4_321.75f;

    private static readonly string[] OwnSources =
    [
        "path.maximum-decline", "path.maximum-relative-decline", "path.turning-point-count", "path.zero-crossing-count",
        "information.shannon-entropy", "information.gini-impurity", "information.binary-shannon-entropy"
    ];

    private static readonly int[] FullScaleWidths = [2, 21, 89];

    /// <summary>Gets the sources that gained a kernel.</summary>
    public static TheoryData<string> Sources => [.. NewKernelSourcesOrPlaceholder];

    /// <summary>Gets the sources of this group.</summary>
    public static TheoryData<string> PathInformationSources => [.. OwnSources];

    /// <summary>
    /// Verifies the form and its validity sibling equal the direct lift on every row, for every series, width, fill
    /// and the lengths 40, 1,200 and 35,040.
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void KernelRowsEqualTheDirectLiftBitForBit(string source)
    {
        if (IsPlaceholder(source))
            return;
        var failures = DifferentialMatrix(source, []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Verifies the same at 864,000 rows and widths 2, 21 and 89.</summary>
    [Fact]
    [Trait("Category", "WindowFullScale")]
    public void KernelRowsEqualTheDirectLiftAtFullScale()
    {
        var failures = new List<string>();
        var series = CreateSeries(FullScaleLength, 20_261_204).ToArray();
        foreach (var source in OwnSources)
            failures.AddRange(DifferentialFailures(source, series, FullScaleWidths, []));

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Verifies zero, negative and signed-zero maxima, all-zero windows and mixed signs.</summary>
    [Theory]
    [MemberData(nameof(PathInformationSources))]
    public void ZeroAndNegativeMaximaAndAllZeroWindowsMatch(string source)
    {
        var failures = DifferentialFailures(
            source,
            [
                ("all-zero", new float[64]),
                ("negative-zero", Enumerable.Repeat(-0f, 64).ToArray()),
                ("negative-maxima", Enumerable.Range(0, 64).Select(i => -1f - i % 5 - i * 0.25f).ToArray()),
                ("zero-maximum", Enumerable.Range(0, 64).Select(i => i % 4 == 0 ? 0f : -(i % 7) * 0.5f).ToArray()),
                ("zero-then-up", Enumerable.Range(0, 64).Select(i => i % 8 < 3 ? 0f : i % 8 - 3f).ToArray()),
                ("mixed", Enumerable.Range(0, 64).Select(i => (i % 6 - 2.5f) * (i % 3 == 0 ? -1f : 1f)).ToArray())
            ],
            [1, 2, 3, 5, 8, 64, 65],
            []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies differences that overflow to infinity count as turning points as the lift does.</summary>
    [Theory]
    [MemberData(nameof(PathInformationSources))]
    public void OverflowScaleDifferencesMatch(string source)
    {
        var failures = DifferentialFailures(
            source,
            [
                ("alternating-max", Enumerable.Range(0, 48).Select(i => i % 2 == 0 ? float.MaxValue : -float.MaxValue).ToArray()),
                ("alternating-3e38", Enumerable.Range(0, 48).Select(i => i % 2 == 0 ? 3e38f : -3e38f).ToArray()),
                ("ramp-3e38", Enumerable.Range(0, 48).Select(i => i % 3 == 0 ? 3e38f : i % 3 == 1 ? -3e38f : -2.9e38f).ToArray()),
                ("max-zero", Enumerable.Range(0, 48).Select(i => i % 4 < 2 ? float.MaxValue : i % 4 == 2 ? 0f : -float.MaxValue).ToArray())
            ],
            [2, 3, 4, 7, 48, 49],
            []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies exact zeros, negative zeros and sign changes through zeros for the zero-crossing count.</summary>
    [Theory]
    [MemberData(nameof(PathInformationSources))]
    public void ExactZerosMatch(string source)
    {
        float[] cycle = [1f, 0f, -1f, -0f, 0f, 2f, 0f, 0f, -3f, 1e-45f, -1e-45f, 0f, 4f];
        var failures = DifferentialFailures(
            source,
            [("zero-cycle", Enumerable.Range(0, 130).Select(i => cycle[i % cycle.Length]).ToArray())],
            [1, 2, 3, 4, 6, 13, 26, 130, 131],
            []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies the information forms on rows that are valid distributions, invalid by a sum just above or just
    /// below the tolerance 1e-5 from 1, and invalid by a negative entry.
    /// </summary>
    [Theory]
    [InlineData("information.shannon-entropy")]
    [InlineData("information.gini-impurity")]
    [InlineData("information.binary-shannon-entropy")]
    public void ProbabilityRowsValidAndInvalidMatch(string source)
    {
        float[] pairs =
        [
            0.5f, 0.5f,
            0.5f, 0.5f + 1.01e-5f, 0.5f, 0.5f - 1.01e-5f,
            0.5f, 0.5f + 0.99e-5f, 0.5f, 0.5f - 0.99e-5f,
            0.5f, 0.5f + 1e-5f, 0.5f, 0.5f - 1e-5f,
            0.75f, -0.25f, 1.25f, -0.25f, 0f, 1f, 1f, 0f, 0f, 0f,
            0.25f, 0.75f, 0.1f, 0.2f, 0.7f
        ];
        var series = Enumerable.Range(0, 300).Select(i => pairs[i % pairs.Length]).ToArray();
        var failures = DifferentialFailures(
            source,
            [("probability-pairs", series), ("quarters", Enumerable.Repeat(0.25f, 64).ToArray())],
            [1, 2, 3, 4, 5, 8, 31, 300, 301],
            []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies non-finite elements. The public API cannot put one into a series: MathBlockValue.Vector throws
    /// (MathBlockVector.cs:17) and an upstream-invalid vector makes the whole result invalid. The kernel form must
    /// give the lift's whole-result invalid with the same reason, and the sibling too.
    /// </summary>
    [Theory]
    [MemberData(nameof(PathInformationSources))]
    public void NonFiniteSeriesElementsAreRejectedAsTheLiftRejectsThem(string source)
    {
        foreach (var nonfinite in new[] { float.NaN, float.PositiveInfinity, float.NegativeInfinity })
        {
            foreach (var position in new[] { 0, 1, 3 })
            {
                var values = new float[] { 0.25f, 0.25f, 0.25f, 0.25f };
                values[position] = nonfinite;
                Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(values));
            }
        }

        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "upstream");
        var fill = MathBlockValue.Scalar(Sentinel);
        var form = Difference(
            DirectForm(source).Evaluate(invalid, MathBlockValue.Scalar(2f), fill),
            Form(source).Evaluate(invalid, MathBlockValue.Scalar(2f), fill));
        var validity = Difference(
            DirectValidity(source).Evaluate(invalid, MathBlockValue.Scalar(2f)),
            Validity(source).Evaluate(invalid, MathBlockValue.Scalar(2f)));

        Assert.False(Form(source).Evaluate(invalid, MathBlockValue.Scalar(2f), fill).IsValid);
        Assert.Null(form);
        Assert.Null(validity);
    }

    /// <summary>
    /// Verifies the contract's list, options and span overloads give the kernel form's result equal to the same
    /// overload on the form without its kernel, for an input that is invalid as a whole (the only way a NaN or
    /// infinite element can arrive) and for a sample of the regular series, widths and fills.
    /// </summary>
    [Theory]
    [MemberData(nameof(PathInformationSources))]
    public void ContractOverloadsEqualTheDirectLift(string source)
    {
        var failures = new List<string>();
        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "upstream");
        foreach (var width in new[] { 2, 3, 21 })
            failures.AddRange(OverloadFailures(source, "invalid-input", invalid, 5, width, Sentinel));
        foreach (var (name, series) in CreateSeries(200, 20_261_205))
        {
            var x = MathBlockValue.Vector(series);
            foreach (var width in new[] { 1, 3, 8, 21, 200, 201 })
            {
                failures.AddRange(OverloadFailures(source, name, x, series.Length, width, Sentinel));
                failures.AddRange(OverloadFailures(source, name, x, series.Length, width, series[^1]));
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static List<string> OverloadFailures(string source, string name, MathBlockValue x, int count, int width, float fill)
    {
        var failures = new List<string>();
        var kernel = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1");
        var direct = (MathBlockCudaOperationContract)typeof(MathBlockCudaOperationContract)
            .GetConstructors(BindingFlags.NonPublic | BindingFlags.Instance)[0]
            .Invoke([DirectForm(source), MathBlockCudaOperationFamily.Window, kernel.Opcode, kernel.NativeBlockSize, string.Empty]);
        IReadOnlyList<MathBlockValue> inputs = [x, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)];
        var where = $"{source} {name} w={width} fill={fill}";

        var list = Difference(direct.EvaluateCoreCLR(inputs), kernel.EvaluateCoreCLR(inputs));
        if (list is not null)
            failures.Add($"{where}: list {list}");
        var options = Difference(
            direct.EvaluateCoreCLR(inputs, MathBlockDomainOptions.Default),
            kernel.EvaluateCoreCLR(inputs, MathBlockDomainOptions.Default));
        if (options is not null)
            failures.Add($"{where}: options {options}");

        var expectedRows = new float[count + 3];
        var actualRows = new float[count + 3];
        var expected = direct.EvaluateCoreCLR(inputs.ToArray().AsSpan(), expectedRows, MathBlockDomainOptions.Default);
        var actual = kernel.EvaluateCoreCLR(inputs.ToArray().AsSpan(), actualRows, MathBlockDomainOptions.Default);
        if (expected != actual)
            failures.Add($"{where}: span evaluation {actual}, expected {expected}");
        else if (expected.IsValid)
            for (var row = 0; row < expected.Rows; row++)
                if (BitConverter.SingleToInt32Bits(expectedRows[row]) != BitConverter.SingleToInt32Bits(actualRows[row]))
                {
                    failures.Add($"{where}: span row {row} bits {BitConverter.SingleToInt32Bits(actualRows[row]):X8}, expected {BitConverter.SingleToInt32Bits(expectedRows[row]):X8}");
                    break;
                }
        return failures;
    }
}
