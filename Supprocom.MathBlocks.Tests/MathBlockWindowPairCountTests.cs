using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The window forms of Kendall tau-b, recurrence rate and Spearman correlation keep whole-number counts from row to row. Every row,
/// on CoreCLR and on the device, is compared bit for bit with the source operation on that row's window alone.
/// </summary>
public sealed class MathBlockWindowPairCountTests
{
    private const float Fill = -7f;

    private static readonly string[] Sources = ["statistics.kendall-tau-b", "path.recurrence-rate", "statistics.spearman-correlation"];

    private static readonly string[] Classes = ["ordinary", "tied", "constant", "zeros", "subnormal", "extreme", "mixed"];

    // Spearman's 32-bit accumulation, which the reference uses, is exact up to this width.
    private const int WidestExactWidth = 369;

    /// <summary>Verifies every CoreCLR row against the source operation on its window.</summary>
    [Fact]
    public void CoreClrRowsMatchTheSourceOnEachWindow()
    {
        var failures = new List<string>();
        foreach (var source in Sources)
        {
            foreach (var width in new[] { 1, 2, 3, 7, 8, 9, 12, 33, 89, 256, WidestExactWidth, 700 })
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

    /// <summary>Verifies every device row, in one launch of many blocks, against CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void DeviceRowsMatchCoreClr()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var worker = new MathBlocksCUDAWorker();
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
                            var actual = RunOnDevice(worker, identifier, inputs, width, withFill);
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

    /// <summary>Writes the device cost per row of each form next to the window mean's at the same width.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void DeviceCostPerRowNextToTheMean()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const int rows = 1_000_000;
        var worker = new MathBlocksCUDAWorker();
        foreach (var width in new[] { 12, 89, 256 })
        {
            foreach (var className in Classes)
            {
                var mean = DeviceNanosecondsPerRow(worker, "window.vector.mean", Inputs("vector.mean", className, rows), width);
                foreach (var source in Sources)
                {
                    var cost = DeviceNanosecondsPerRow(worker, $"window.{source}", Inputs(source, className, rows), width);
                    Console.WriteLine(string.Create(
                        System.Globalization.CultureInfo.InvariantCulture,
                        $"{source} w={width} {className}: {cost:F1} ns/row, mean {mean:F1}, {cost / mean:F2}x"));
                }
            }
        }
    }

    private static double DeviceNanosecondsPerRow(MathBlocksCUDAWorker worker, string identifier, MathBlockValue[] inputs, int width)
    {
        var all = FormInputs(identifier, inputs, width, withFill: true);
        using var compiled = Compile(worker, identifier, all);
        var named = Named(all);
        compiled.Execute(named);
        var best = double.MaxValue;
        for (var round = 0; round < 5; round++)
        {
            var watch = System.Diagnostics.Stopwatch.StartNew();
            compiled.Execute(named);
            best = Math.Min(best, watch.Elapsed.TotalNanoseconds / inputs[0].AsVector().Count);
        }

        return best;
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

    private static MathBlocksCUDAProgram Compile(MathBlocksCUDAWorker worker, string identifier, MathBlockValue[] inputs)
    {
        var operation = MathBlockWindowTestSupport.Windowed.Get(identifier);
        var builder = new MathBlockProgramBuilder(MathBlockWindowTestSupport.Windowed);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        return worker.CompileWithOptions(program, new MathBlocksCudaOptions(), Named(inputs));
    }

    private static MathBlockValue RunOnDevice(MathBlocksCUDAWorker worker, string identifier, MathBlockValue[] inputs, int width, bool withFill)
    {
        var all = FormInputs(identifier, inputs, width, withFill);
        using var compiled = Compile(worker, identifier, all);
        return compiled.Execute(Named(all))["result"];
    }

    private static MathBlockValue[] Inputs(string source, string className, int rows)
    {
        var random = new Random(20261223);
        var series = source is "path.recurrence-rate" or "vector.mean" ? 1 : 2;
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
        var first = inputs[0].AsVector().Span.ToArray();
        var second = inputs.Length > 1 ? inputs[1].AsVector().Span.ToArray() : [];
        var result = new float[first.Length];
        for (var end = width - 1; end < first.Length; end++)
        {
            var start = end - width + 1;
            var left = first.AsSpan(start, width).ToArray();
            result[end] = source switch
            {
                "path.recurrence-rate" => MathBlockPath.RecurrenceRate(left, 0.5f),
                "statistics.kendall-tau-b" => MathBlockStatistics.KendallTauB(left, second.AsSpan(start, width).ToArray()),
                _ => width <= WidestExactWidth
                    ? MathBlockStatistics.SpearmanCorrelation(left, second.AsSpan(start, width).ToArray())
                    : WholeNumberSpearman(left, second.AsSpan(start, width).ToArray())
            };
        }

        return result;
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
