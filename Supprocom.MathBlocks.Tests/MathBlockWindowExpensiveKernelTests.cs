using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the CoreCLR window slice kernels of the six rank, pseudomedian and paired statistical window forms
/// (<c>vector.rank</c>, <c>statistics.pseudomedian</c>, <c>statistics.kendall-tau-b</c>,
/// <c>statistics.spearman-correlation</c>, <c>statistics.theil-sen-slope</c> and
/// <c>statistics.distance-correlation</c>) equal the direct lift bit for bit on values and validity, match all four
/// <see cref="MathBlockCudaOperationContract"/> CoreCLR overloads, and allocate zero managed memory per row beyond
/// their output buffer.
/// </summary>
public sealed class MathBlockWindowExpensiveKernelTests
{
    private const float Sentinel = 4_321.75f;
    private const int AllocationWidth = 8;
    private const int ShortRows = 4_096;
    private const int LongRows = 16_384;
    private const int OutputBytesPerRow = 8;
    private const int SlackBytes = 2_048;

    private static readonly string[] SingleSeriesSources =
    [
        "vector.rank",
        "statistics.pseudomedian"
    ];

    private static readonly string[] PairSeriesSources =
    [
        "statistics.kendall-tau-b",
        "statistics.spearman-correlation",
        "statistics.theil-sen-slope",
        "statistics.distance-correlation"
    ];

    private static readonly int[] Widths = [1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 96];

    private static readonly int[] LinearLengths = [40, 320, 1_600];

    private static readonly int[] QuadraticLengths = [40, 200];

    /// <summary>Gets the six window sources covered by this kernel suite.</summary>
    public static TheoryData<string> Sources => [.. SingleSeriesSources, .. PairSeriesSources];

    private static int[] LengthsFor(string source) =>
        string.Equals(source, "vector.rank", StringComparison.Ordinal) ||
        string.Equals(source, "statistics.spearman-correlation", StringComparison.Ordinal)
            ? LinearLengths
            : QuadraticLengths;

    /// <summary>
    /// Verifies each kernel form and its <c>window-valid.*</c> sibling equal the direct lift bit for bit across single
    /// and paired series (random, ties, signed zeros, constant runs, overflow-scale, subnormals and negatives).
    /// </summary>
    /// <param name="source">The window source identifier.</param>
    [Theory]
    [MemberData(nameof(Sources))]
    public void KernelRowsEqualTheDirectLiftBitForBit(string source)
    {
        var failures = new List<string>();
        var single = Array.IndexOf(SingleSeriesSources, source) >= 0;
        var lengths = LengthsFor(source);
        for (var lengthIndex = 0; lengthIndex < lengths.Length; lengthIndex++)
        {
            var length = lengths[lengthIndex];
            var widths = WidthsFor(length);
            if (single)
                CompareSingleSeries(source, length, widths, failures);
            else
                ComparePairedSeries(source, length, widths, failures);
            if (failures.Count >= 40)
                break;
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies all four <see cref="MathBlockCudaOperationContract"/> CoreCLR overloads (params, list, list with
    /// domain options and span) produce identical value bits, validity and invalid reasons as the direct lift.
    /// </summary>
    /// <param name="source">The window source identifier.</param>
    [Theory]
    [MemberData(nameof(Sources))]
    public void ContractOverloadsEqualTheDirectLift(string source)
    {
        var failures = new List<string>();
        var pair = Array.IndexOf(PairSeriesSources, source) >= 0;
        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "upstream");
        var validShort = MathBlockValue.Vector([1f, -2f, 3f, 0f, 4f, -1f, 2f, 2f, -0f, 0f, 5f, 1.5f]);
        MathBlockValue[] invalidSeries = pair ? [invalid, validShort] : [invalid];
        foreach (var width in new[] { 1, 3, 5, 13 })
        {
            var difference = ContractDifference(source, invalidSeries, width, Sentinel, 12);
            if (difference is not null)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{source} invalid w={width}: {difference}"));
        }

        var series = MathBlockWindowKernelTestSupport.CreateSeries(160, 20_261_207).ToArray();
        for (var index = 0; index < series.Length; index++)
        {
            var left = MathBlockValue.Vector(series[index].Series);
            var right = MathBlockValue.Vector(series[(index + 3) % series.Length].Series);
            MathBlockValue[] sourceInputs = pair ? [left, right] : [left];
            foreach (var width in new[] { 1, 2, 3, 5, 8, 21, 160, 161 })
            {
                foreach (var fill in new[] { Sentinel, series[index].Series[^1] })
                {
                    var difference = ContractDifference(source, sourceInputs, width, fill, 160);
                    if (difference is not null)
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"{source} {series[index].Name} w={width} fill={fill}: {difference}"));
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies the kernel path allocates zero managed bytes per row beyond the output vector itself.
    /// </summary>
    /// <param name="source">The window source identifier.</param>
    [Theory]
    [MemberData(nameof(Sources))]
    public void KernelRunAllocatesNothingPerRowBeyondItsOutput(string source)
    {
        var form = Form(source);
        var shortInputs = FormInputs(CreateSourceInputs(source, ShortRows, AllocationWidth, 20_261_208), AllocationWidth, Fill(source));
        var longInputs = FormInputs(CreateSourceInputs(source, LongRows, AllocationWidth, 20_261_209), AllocationWidth, Fill(source));
        Run(form, longInputs);
        Run(form, shortInputs);
        var extra = Allocated(form, longInputs) - Allocated(form, shortInputs);
        var allowed = (long)(LongRows - ShortRows) * OutputBytesPerRow + SlackBytes;
        Assert.True(
            extra <= allowed,
            string.Create(
                CultureInfo.InvariantCulture,
                $"{source}: {extra} extra bytes for {LongRows - ShortRows} extra rows; at most {allowed} allowed."));
    }

    private static int[] WidthsFor(int length) =>
        [.. Widths.Where(width => width <= 96).Append(Math.Min(length, 128)).Append(length + 1).Distinct()];

    private static void CompareSingleSeries(string source, int length, int[] widths, List<string> failures)
    {
        foreach (var (name, values) in MathBlockWindowKernelTestSupport.CreateSeries(length, 20_261_206 + length))
        {
            MathBlockValue[] inputs = [MathBlockValue.Vector(values)];
            CompareWidths(source, name, inputs, values[^1], widths, failures);
            if (failures.Count >= 40)
                return;
        }
    }

    private static void ComparePairedSeries(string source, int length, int[] widths, List<string> failures)
    {
        var pool = MathBlockWindowKernelTestSupport.CreateSeries(length, 20_261_210 + length).ToArray();
        for (var index = 0; index < pool.Length; index++)
        {
            var left = MathBlockValue.Vector(pool[index].Series);
            var same = MathBlockValue.Vector(pool[index].Series);
            var partner = pool[(index + 2) % pool.Length];
            var right = MathBlockValue.Vector(partner.Series);
            CompareWidths(source, pool[index].Name + "+self", [left, same], pool[index].Series[^1], widths, failures);
            CompareWidths(source, pool[index].Name + "+" + partner.Name, [left, right], pool[index].Series[^1], widths, failures);
            if (failures.Count >= 40)
                return;
        }
    }

    private static void CompareWidths(
        string source,
        string label,
        MathBlockValue[] sourceInputs,
        float tailFill,
        int[] widths,
        List<string> failures)
    {
        for (var index = 0; index < widths.Length; index++)
        {
            var width = widths[index];
            foreach (var fill in new[] { Sentinel, tailFill })
            {
                var formInputs = FormInputs(sourceInputs, width, MathBlockValue.Scalar(fill));
                var difference = Difference(DirectForm(source).Evaluate(formInputs), Form(source).Evaluate(formInputs));
                if (difference is not null)
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"{source} {label} w={width} fill={fill}: form {difference}"));
            }

            var validityInputs = ValidityInputs(sourceInputs, width);
            var sibling = Difference(DirectValidity(source).Evaluate(validityInputs), Validity(source).Evaluate(validityInputs));
            if (sibling is not null)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{source} {label} w={width}: sibling {sibling}"));
            if (failures.Count >= 40)
                return;
        }
    }

    private static string? ContractDifference(
        string source,
        MathBlockValue[] sourceInputs,
        int width,
        float fill,
        int rows)
    {
        var kernel = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1");
        var direct = DirectForm(source);
        MathBlockValue[] inputs = [.. sourceInputs, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)];
        string[] names = ["params", "list", "options", "span"];
        var expected = DirectOutcomes(direct, inputs, rows);
        var actual = ContractOutcomes(kernel, inputs, rows);
        for (var index = 0; index < names.Length; index++)
        {
            if (!string.Equals(expected[index], actual[index], StringComparison.Ordinal))
                return $"{names[index]} overload {actual[index]}, expected {expected[index]}";
        }

        return null;
    }

    private static string[] DirectOutcomes(MathBlockOperation direct, MathBlockValue[] inputs, int rows) =>
    [
        Describe(() => Dump(direct.Evaluate(inputs))),
        Describe(() => Dump(direct.Evaluate((IReadOnlyList<MathBlockValue>)inputs.ToList()))),
        Describe(() => Dump(direct.Evaluate(inputs.ToList(), MathBlockDomainOptions.Default))),
        Describe(() =>
        {
            var value = direct.Evaluate(inputs.ToList(), MathBlockDomainOptions.Default);
            if (!value.IsValid)
                return $"{new MathBlockEvaluation(false, value.Type.Rows, 0)}|";
            var vector = value.AsVector().ToArray();
            if (rows < vector.Length)
            {
#pragma warning disable CA2208
                throw new ArgumentException(
                    string.Create(CultureInfo.InvariantCulture, $"The output span needs {vector.Length} elements; it has {rows}."),
                    "output");
#pragma warning restore CA2208
            }

            return $"{new MathBlockEvaluation(true, vector.Length, 0)}|{Bits(vector)}";
        })
    ];

    private static string[] ContractOutcomes(MathBlockCudaOperationContract contract, MathBlockValue[] inputs, int rows) =>
    [
        Describe(() => Dump(contract.EvaluateCoreCLR(inputs))),
        Describe(() => Dump(contract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs.ToList()))),
        Describe(() => Dump(contract.EvaluateCoreCLR(inputs.ToList(), MathBlockDomainOptions.Default))),
        Describe(() =>
        {
            var output = new float[rows];
            var evaluation = contract.EvaluateCoreCLR(inputs.AsSpan(), output, MathBlockDomainOptions.Default);
            return $"{evaluation}|{(evaluation.IsValid ? Bits(output.Take(evaluation.Rows)) : string.Empty)}";
        })
    ];

    private static string Describe(Func<string> evaluate)
    {
        try
        {
            return evaluate();
        }
        catch (ArgumentException exception)
        {
            return $"{exception.GetType().Name}: {exception.Message}";
        }
    }

    private static string Dump(MathBlockValue value) =>
        value.IsValid ? $"{value.Type}|{Bits(value.AsVector().ToArray())}" : $"invalid|{value.InvalidReason}";

    private static string Bits(IEnumerable<float> values) =>
        string.Join(',', values.Select(value => BitConverter.SingleToInt32Bits(value).ToString("x8", CultureInfo.InvariantCulture)));

    private static MathBlockValue Fill(string source)
    {
        var inputs = CreateSourceInputs(source, 8, AllocationWidth, 20_261_208);
        var unit = Form(source).ResolveOutputType(
            [.. inputs.Select(input => input.Type), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
        return MathBlockValue.Scalar(-98_765.25f, unit);
    }

    private static long Allocated(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var smallest = long.MaxValue;
        for (var round = 0; round < 3; round++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            Run(form, inputs);
            smallest = Math.Min(smallest, GC.GetAllocatedBytesForCurrentThread() - before);
        }

        return smallest;
    }

    private static void Run(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var result = form.Evaluate(inputs);
        if (!result.IsValid)
            throw new InvalidOperationException("Whole output invalid: " + result.InvalidReason);
    }
}
