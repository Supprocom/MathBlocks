using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The window forms of Kendall tau-b, recurrence rate and Spearman correlation keep whole-number counts from row to row. Every row,
/// on CoreCLR and on the device, is compared bit for bit with the source operation on that row's window alone.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockWindowPairCountTests(ITestOutputHelper output)
{
    private const float Fill = -7f;

    private static readonly MathBlockOperation RecurrenceRateOperation = MathBlockCatalog.Standard.Get("path.recurrence-rate");
    private static readonly MathBlockOperation KendallTauBOperation = MathBlockCatalog.Standard.Get("statistics.kendall-tau-b");
    private static readonly MathBlockOperation SpearmanCorrelationOperation = MathBlockCatalog.Standard.Get("statistics.spearman-correlation");

    private static readonly string[] Sources = ["statistics.kendall-tau-b", "path.recurrence-rate", "statistics.spearman-correlation"];

    private static readonly string[] Classes = ["ordinary", "tied", "constant", "zeros", "subnormal", "extreme", "mixed", "trend"];

    // Spearman's 32-bit accumulation, which the reference uses, is exact up to this width.
    private const int WidestExactWidth = 369;

    /// <summary>Verifies every CoreCLR row against the source operation on its window.</summary>
    [Fact]
    public void CoreClrRowsMatchTheSourceOnEachWindow()
    {
        var failures = new List<string>();
        foreach (var source in Sources)
        {
            foreach (var width in new[] { 1, 2, 3, 7, 8, 9, 12, 31, 32, 33, 89, 256, WidestExactWidth, 700 })
            {
                foreach (var className in Classes)
                {
                    var rows = width + 75;
                    var inputs = Inputs(source, className, rows);
                    var expected = Reference(source, inputs, width);
                    var form = Run($"window.{source}", inputs, width, withFill: true).AsVector();
                    var validity = Run($"window-valid.{source}", inputs, width, withFill: false).AsBooleanVector();
                    Compare($"{source} w={width} {className}", expected, width, form, validity, failures);
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>
    /// Measures the largest error of the window Spearman correlation at width 512, past the 32-bit accumulation's exact range,
    /// against the correlation of exact whole-number sums, on 100,000 windows of ordinary data and 20,000 of every edge class, and
    /// the same for the source operation on each window, whose sums are rounded as they grow.
    /// </summary>
    [Fact]
    public void SpearmanLargestErrorAtWidth512()
    {
        const int width = 512;
        var failures = new List<string>();
        foreach (var className in Classes)
        {
            var windows = string.Equals(className, "ordinary", StringComparison.Ordinal) ? 100_000 : 20_000;
            var inputs = Inputs("statistics.spearman-correlation", className, windows + width - 1);
            var left = inputs[0].AsVector().ToArray();
            var right = inputs[1].AsVector().ToArray();
            var form = Run("window.statistics.spearman-correlation", inputs, width, withFill: true).AsVector();
            var largest = 0.0;
            var largestOfSource = 0.0;
            var wrongFills = 0;
            var gate = new Lock();
            Parallel.For(width - 1, left.Length, () => (Error: 0.0, Source: 0.0, Fills: 0), (end, _, local) =>
            {
                var x = left.AsSpan(end - width + 1, width).ToArray();
                var y = right.AsSpan(end - width + 1, width).ToArray();
                var exact = ExactSpearman(x, y);
                if (double.IsNaN(exact))
                    return (local.Error, local.Source, local.Fills + (form[end] == Fill ? 0 : 1));
                return (
                    Math.Max(local.Error, Math.Abs(form[end] - exact)),
                    Math.Max(
                        local.Source,
                        Math.Abs(EvaluateScalarOrNaN(SpearmanCorrelationOperation, MathBlockValue.VectorOwned(x, default), MathBlockValue.VectorOwned(y, default)) - exact)),
                    local.Fills);
            }, local =>
            {
                lock (gate)
                {
                    largest = Math.Max(largest, local.Error);
                    largestOfSource = Math.Max(largestOfSource, local.Source);
                    wrongFills += local.Fills;
                }
            });

            output.WriteLine(string.Create(
                System.Globalization.CultureInfo.InvariantCulture,
                $"spearman w={width} {className}: {windows} windows, largest error {largest:E3}, of the source on each window {largestOfSource:E3}"));
            if (wrongFills != 0)
                failures.Add($"{className}: {wrongFills} constant windows without the fill");
            if (largest > largestOfSource)
                failures.Add($"{className}: {largest:E3} above {largestOfSource:E3}");
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // Pearson on the average ranks from exact whole sums, in double; NaN for a constant series.
    private static double ExactSpearman(float[] left, float[] right)
    {
        var x = SortedCentredDoubledRanks(left);
        var y = SortedCentredDoubledRanks(right);
        long xy = 0, xx = 0, yy = 0;
        for (var index = 0; index < x.Length; index++)
        {
            xy += x[index] * y[index];
            xx += x[index] * x[index];
            yy += y[index] * y[index];
        }

        return xx == 0 || yy == 0 ? double.NaN : xy / Math.Sqrt((double)xx * yy);
    }

    // Twice the average rank less width + 1, from one sort and a walk over the runs of equal values.
    private static long[] SortedCentredDoubledRanks(float[] values)
    {
        var sorted = values.ToArray();
        var order = Enumerable.Range(0, values.Length).ToArray();
        Array.Sort(sorted, order);
        var result = new long[values.Length];
        for (var start = 0; start < sorted.Length;)
        {
            var end = start + 1;
            while (end < sorted.Length && sorted[end] == sorted[start])
                end++;
            for (var index = start; index < end; index++)
                result[order[index]] = start + 1L + end - (values.Length + 1L);
            start = end;
        }

        return result;
    }

    /// <summary>Verifies the whole-vector correlations on the device against CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void DeviceWholeVectorCorrelationsMatchCoreClr()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        foreach (var source in new[] { "statistics.spearman-correlation", "statistics.kendall-tau-b" })
        {
            var operation = MathBlockCatalog.Standard.Get(source, 1);
            foreach (var rows in new[] { 1, 2, 3, 9, 24, 25, 300, 5_000 })
            {
                foreach (var className in Classes)
                {
                    var inputs = Inputs(source, className, rows);
                    var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
                    var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
                    var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
                    var expected = operation.Evaluate(inputs);
                    var actual = MathBlockCudaHarness.Execute(program, Named(inputs))["result"];
                    if (expected.IsValid != actual.IsValid ||
                        (expected.IsValid && BitConverter.SingleToInt32Bits(expected.AsScalar()) != BitConverter.SingleToInt32Bits(actual.AsScalar())))
                        failures.Add($"{source} {className} rows={rows}: valid={actual.IsValid}, expected valid={expected.IsValid}");
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>Verifies every device row, in one launch of many blocks, against CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void DeviceRowsMatchCoreClr()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        foreach (var source in Sources)
        {
            foreach (var width in new[] { 1, 2, 12, 89, 256, 700 })
            {
                foreach (var className in Classes)
                {
                    foreach (var rows in new[] { width, width + 300, 20_000 })
                    {
                        var inputs = Inputs(source, className, rows);
                        foreach (var (identifier, withFill) in new[] { ($"window.{source}", true), ($"window-valid.{source}", false) })
                        {
                            var expected = Run(identifier, inputs, width, withFill);
                            var actual = RunOnDevice(identifier, inputs, width, withFill);
                            var difference = Difference(expected, actual);
                            if (difference is not null)
                                failures.Add($"{identifier} w={width} {className} rows={rows}: {difference}");
                        }
                    }
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>
    /// Verifies the Spearman device rows under block sizes whose warps share a window (a multiple of 32) and whose threads
    /// have one each.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData(1)]
    [InlineData(7)]
    [InlineData(32)]
    [InlineData(256)]
    public void DeviceSpearmanRowsMatchCoreClrAtEveryBlockSize(int blockSize)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        const string source = "statistics.spearman-correlation";
        foreach (var width in new[] { 3, 33, 89 })
        {
            foreach (var className in Classes)
            {
                var inputs = Inputs(source, className, 3_000);
                foreach (var (identifier, withFill) in new[] { ($"window.{source}", true), ($"window-valid.{source}", false) })
                {
                    var actual = RunOnDevice(identifier, inputs, width, withFill, blockSize);
                    var difference = Difference(Run(identifier, inputs, width, withFill), actual);
                    if (difference is not null)
                        failures.Add($"{identifier} block {blockSize} w={width} {className}: {difference}");
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    private static MathBlockValue[] FormInputs(string identifier, MathBlockValue[] inputs, int width, bool withFill)
    {
        // The recurrence radius is the only scalar parameter.
        MathBlockValue[] source = identifier.EndsWith("path.recurrence-rate", StringComparison.Ordinal)
            ? [inputs[0], MathBlockValue.Scalar(0.5f)]
            : inputs;
        return withFill ? [.. source, MathBlockValue.Scalar(width), MathBlockValue.Scalar(Fill)] : [.. source, MathBlockValue.Scalar(width)];
    }

    private static MathBlockValue Run(string identifier, MathBlockValue[] inputs, int width, bool withFill) =>
        MathBlockWindowTestSupport.Windowed.Get(identifier).Evaluate(FormInputs(identifier, inputs, width, withFill));

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
        inputs.Select((input, index) => (Name: $"input-{index}", input)).ToDictionary(item => item.Name, item => item.input, StringComparer.Ordinal);

    private static MathBlockProgram Build(string identifier, MathBlockValue[] inputs)
    {
        var operation = MathBlockWindowTestSupport.Windowed.Get(identifier);
        var builder = new MathBlockProgramBuilder(MathBlockWindowTestSupport.Windowed);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        return builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
    }

    private static MathBlockValue RunOnDevice(
        string identifier, MathBlockValue[] inputs, int width, bool withFill, int blockSize = MathBlockCudaDeviceModule.DispatcherBlockSize)
    {
        var all = FormInputs(identifier, inputs, width, withFill);
        return MathBlockCudaHarness.Run(Build(identifier, all), Named(all), blockSize: blockSize).Outputs["result"];
    }

    private static MathBlockValue[] Inputs(string source, string className, int rows)
    {
        var random = new Random(20261223);
        var series = string.Equals(source, "path.recurrence-rate", StringComparison.Ordinal) || string.Equals(source, "vector.mean", StringComparison.Ordinal) ? 1 : 2;
        var result = new MathBlockValue[series];
        for (var index = 0; index < series; index++)
        {
            var values = new float[rows];
            for (var row = 0; row < rows; row++)
            {
                values[row] = className switch
                {
                    "ordinary" => (float)(random.NextDouble() * 20 - 10),
                    "tied" => random.Next(-2, 3),
                    "constant" => 5.5f,
                    "zeros" => random.Next(2) == 0 ? -0f : 0f,
                    "subnormal" => BitConverter.Int32BitsToSingle(random.Next(1, 0x007F_FFFF)) * (random.Next(2) == 0 ? -1f : 1f),
                    "trend" => (row * 0.01f) + (float)random.NextDouble(),
                    "extreme" => (float)(random.NextDouble() * 2 - 1) * 3.0e38f,
                    _ => random.Next(4) switch { 0 => -0f, 1 => random.Next(-2, 3), 2 => 3.0e38f, _ => (float)random.NextDouble() }
                };
            }

            result[index] = MathBlockValue.Vector(values);
        }

        return result;
    }

    private static float[] Reference(string source, MathBlockValue[] inputs, int width)
    {
        var first = inputs[0].AsVector().ToArray();
        var second = inputs.Length > 1 ? inputs[1].AsVector().ToArray() : [];
        var result = new float[first.Length];
        for (var end = width - 1; end < first.Length; end++)
        {
            var start = end - width + 1;
            var left = first.AsSpan(start, width).ToArray();
            result[end] = source switch
            {
                "path.recurrence-rate" => EvaluateScalarOrNaN(RecurrenceRateOperation, MathBlockValue.VectorOwned(left, default), MathBlockValue.Scalar(0.5f)),
                "statistics.kendall-tau-b" => EvaluateScalarOrNaN(KendallTauBOperation, MathBlockValue.VectorOwned(left, default), MathBlockValue.VectorOwned(second.AsSpan(start, width).ToArray(), default)),
                _ => width <= WidestExactWidth
                    ? EvaluateScalarOrNaN(SpearmanCorrelationOperation, MathBlockValue.VectorOwned(left, default), MathBlockValue.VectorOwned(second.AsSpan(start, width).ToArray(), default))
                    : WholeNumberSpearman(left, second.AsSpan(start, width).ToArray())
            };
        }

        return result;
    }

    private static float EvaluateScalarOrNaN(MathBlockOperation operation, params MathBlockValue[] inputs)
    {
        var result = operation.Evaluate(inputs);
        return result.IsValid ? result.AsScalar() : float.NaN;
    }

    // Pearson on the average ranks with every sum a whole number, for the widths past the 32-bit accumulation's exact range.
    private static float WholeNumberSpearman(float[] left, float[] right)
    {
        var x = CentredDoubledRanks(left);
        var y = CentredDoubledRanks(right);
        Int128 xy = 0, xx = 0, yy = 0;
        for (var index = 0; index < x.Length; index++)
        {
            xy += x[index] * y[index];
            xx += x[index] * x[index];
            yy += y[index] * y[index];
        }

        var covariance = (float)(long)xy * 0.25f / x.Length;
        var leftVariance = (float)(long)xx * 0.25f / x.Length;
        var rightVariance = (float)(long)yy * 0.25f / x.Length;
        return covariance / (MathF.Sqrt(leftVariance) * MathF.Sqrt(rightVariance));
    }

    private static long[] CentredDoubledRanks(float[] values)
    {
        var sorted = values.ToArray();
        Array.Sort(sorted);
        var result = new long[values.Length];
        for (var index = 0; index < values.Length; index++)
        {
            var less = sorted.Count(other => other < values[index]);
            var equal = sorted.Count(other => other == values[index]);
            result[index] = 2L * less + equal - values.Length;
        }

        return result;
    }

    private static void Compare(string name, float[] expected, int width, MathBlockVector form, MathBlockBooleanVector validity, List<string> failures)
    {
        for (var row = 0; row < expected.Length; row++)
        {
            var computed = row >= width - 1 && float.IsFinite(expected[row]);
            var value = computed ? expected[row] : Fill;
            if (validity[row] != computed || BitConverter.SingleToInt32Bits(form[row]) != BitConverter.SingleToInt32Bits(value))
            {
                failures.Add($"{name} row {row}: {form[row]} ({validity[row]}), expected {value} ({computed})");
                return;
            }
        }
    }

    private static string? Difference(MathBlockValue expected, MathBlockValue actual)
    {
        if (!actual.IsValid)
            return $"invalid: {actual.InvalidReason}";
        if (expected.Type.Kind == MathBlockValueKind.BooleanVector)
        {
            var flags = expected.AsBooleanVector();
            for (var row = 0; row < flags.Count; row++)
                if (flags[row] != actual.AsBooleanVector()[row])
                    return $"row {row}: {actual.AsBooleanVector()[row]}, expected {flags[row]}";
            return null;
        }

        var values = expected.AsVector();
        for (var row = 0; row < values.Count; row++)
            if (BitConverter.SingleToInt32Bits(values[row]) != BitConverter.SingleToInt32Bits(actual.AsVector()[row]))
                return $"row {row}: {actual.AsVector()[row]}, expected {values[row]}";
        return null;
    }
}
