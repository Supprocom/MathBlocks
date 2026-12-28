using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The operations with a span kernel give one result by either call: the value evaluation and the evaluation into a
/// caller's span. While a second implementation is being removed, MATHBLOCKS_RECORD names a folder outside the
/// repository: a run writes the results of the value evaluation there, and a later run compares with them.
/// </summary>
public sealed class MathBlockOnePathTests
{
    private const string RecordVariable = "MATHBLOCKS_RECORD";

    private static readonly float[] Specials =
        [-0f, 0f, 1f, -1f, 1.4e-45f, -1.4e-45f, 3.4e38f, -3.4e38f, 1.1754942e-38f, 9007199254740993f, 0.1f, -2.5f];

    private static readonly float[] Scalars = [-0f, 0f, 1f, -1f, 2f, 3f, 0.5f, 64f, 3.4e38f];

    /// <summary>Lists every operation of the registry that has a span kernel of its own; windows have their own forms.</summary>
    public static TheoryData<string> Operations
    {
        get
        {
            var find = typeof(MathBlockOperation).Assembly
                .GetType("Supprocom.MathBlocks.MathBlockSpanKernels", throwOnError: true)!
                .GetMethod("Find", BindingFlags.Static | BindingFlags.NonPublic, null, [typeof(string)], null)!;
            var data = new TheoryData<string>();
            foreach (var identity in MathBlockCudaDeviceModule.Operations
                         .Select(static contract => contract.Identity)
                         .Order(StringComparer.Ordinal))
            {
                if (find.Invoke(null, [identity]) is not null)
                    data.Add(identity);
            }

            return data;
        }
    }

    /// <summary>Verifies both calls give the same validity, rows, bits and exceptions on every case.</summary>
    [Theory]
    [MemberData(nameof(Operations))]
    public void BothCallsGiveTheSameResult(string identity)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var differences = new List<string>();
        var output = new float[4096];
        foreach (var (name, inputs) in Cases(contract))
        {
            var value = EvaluateByValue(contract, inputs);
            var requiredLength = Math.Max(value.Values?.Length ?? 0, 4096);
            if (output.Length < requiredLength)
                output = new float[requiredLength];
            else
                Array.Clear(output);
            var span = EvaluateBySpan(contract, inputs, output);
            if (!OutcomesMatch(value, span, output))
            {
                var valueText = value.IsValid ? Bits(value.Values) : value.Text;
                var spanText = span.IsValid ? Bits(output.AsSpan(0, span.Rows)) : span.Text;
                differences.Add($"{name} [{Describe(inputs)}]: value {valueText}; span {spanText}");
            }
        }

        Assert.True(differences.Count == 0, identity + Environment.NewLine + string.Join(Environment.NewLine, differences));
    }

    /// <summary>Verifies the value evaluation gives the results recorded before a change, the reason texts included.</summary>
    [Theory]
    [MemberData(nameof(Operations))]
    public void TheValueEvaluationGivesTheRecordedResults(string identity)
    {
        var folder = Environment.GetEnvironmentVariable(RecordVariable);
        if (string.IsNullOrEmpty(folder))
            return;
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var actual = new StringBuilder();
        foreach (var (name, inputs) in Cases(contract))
            actual.Append(name).Append(": ").Append(ByValue(contract, inputs)).Append('\n');

        var path = Path.Combine(folder, identity + ".txt");
        if (!File.Exists(path))
        {
            Directory.CreateDirectory(folder);
            File.WriteAllText(path, actual.ToString());
        }

        Assert.Equal(File.ReadAllText(path), actual.ToString());
    }

    private static string ByValue(MathBlockCudaOperationContract contract, MathBlockValue[] inputs)
    {
        var outcome = EvaluateByValue(contract, inputs);
        return outcome.IsValid ? Bits(outcome.Values) : outcome.Text!;
    }

    private static (bool IsValid, bool Threw, string? Text, float[]? Values) EvaluateByValue(MathBlockCudaOperationContract contract, MathBlockValue[] inputs)
    {
        try
        {
            var result = contract.EvaluateCoreCLR(inputs);
            if (!result.IsValid)
                return (false, false, "invalid " + result.InvalidReason, null);
            var values = result.Type.Kind == MathBlockValueKind.BooleanVector
                ? result.AsBooleanVector().Select(static flag => flag ? 1f : 0f).ToArray()
                : result.AsVector().ToArray();
            return (true, false, null, values);
        }
#pragma warning disable CA1031 // Both calls must produce the same exception type and message.
        catch (Exception exception)
        {
            return (false, true, $"throws {exception.GetType().Name}: {exception.Message}", null);
        }
#pragma warning restore CA1031
    }

    private static (bool IsValid, bool Threw, string? Text, int Rows) EvaluateBySpan(MathBlockCudaOperationContract contract, MathBlockValue[] inputs, float[] output)
    {
        try
        {
            var result = contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default);
            return result.IsValid ? (true, false, null, result.Rows) : (false, false, "invalid", 0);
        }
#pragma warning disable CA1031 // Both calls must produce the same exception type and message.
        catch (Exception exception)
        {
            return (false, true, $"throws {exception.GetType().Name}: {exception.Message}", 0);
        }
#pragma warning restore CA1031
    }

    private static bool OutcomesMatch(
        (bool IsValid, bool Threw, string? Text, float[]? Values) value,
        (bool IsValid, bool Threw, string? Text, int Rows) span,
        float[] output)
    {
        if (value.IsValid && span.IsValid)
        {
            return MemoryMarshal.Cast<float, int>(value.Values.AsSpan())
                .SequenceEqual(MemoryMarshal.Cast<float, int>(output.AsSpan(0, span.Rows)));
        }

        if (value.IsValid || span.IsValid)
            return false;
        // The span call reports no reason, so both invalid outcomes match without comparing text.
        if (!value.Threw && !span.Threw)
            return true;
        return string.Equals(value.Text, span.Text, StringComparison.Ordinal);
    }

    private static string Bits(ReadOnlySpan<float> values)
    {
        var text = new StringBuilder().Append(values.Length).Append(':');
        foreach (ref readonly var value in values)
            text.Append(' ').Append(BitConverter.SingleToUInt32Bits(value).ToString("x8", CultureInfo.InvariantCulture));
        return text.ToString();
    }

    private static string Describe(MathBlockValue[] inputs) =>
        string.Join(", ", inputs.Select(static input => input.IsValid ? input.Type.ToString() : "invalid " + input.Type));

    // The operation's own cases, then each input replaced in turn by ordinary and edge values of its kind, then all
    // vector inputs resized together.
    private static IEnumerable<(string Name, MathBlockValue[] Inputs)> Cases(MathBlockCudaOperationContract contract)
    {
        var bases = contract.RegressionCases.Select(static item => item.Inputs.ToArray())
            .Append(contract.PerformanceCase.Inputs.ToArray())
            .ToArray();
        for (var baseIndex = 0; baseIndex < bases.Length; baseIndex++)
        {
            var inputs = bases[baseIndex];
            yield return ($"case{baseIndex}", inputs);
            for (var position = 0; position < inputs.Length; position++)
            {
                var variant = 0;
                foreach (var replacement in Replacements(inputs[position]))
                {
                    var changed = (MathBlockValue[])inputs.Clone();
                    changed[position] = replacement;
                    yield return ($"case{baseIndex}.input{position}.{variant++}", changed);
                }
            }

            foreach (var length in new[] { 0, 1, 2, 3, 8, 17, 257 })
            {
                yield return ($"case{baseIndex}.length{length}", inputs.Select(input => Resize(input, length)).ToArray());
            }
        }
    }

    private static IEnumerable<MathBlockValue> Replacements(MathBlockValue input)
    {
        if (!input.IsValid)
            return [];
        return new[] { MathBlockValue.Invalid(input.Type, "an upstream value is invalid") }
            .Concat(input.Type.Kind switch
            {
                MathBlockValueKind.Scalar => Scalars.Select(scalar => MathBlockValue.Scalar(scalar, input.Type.Unit)),
                MathBlockValueKind.Vector => VectorReplacements(input),
                MathBlockValueKind.BooleanVector => BooleanVectorReplacements(input),
                MathBlockValueKind.Matrix => MatrixReplacements(input),
                MathBlockValueKind.ComplexVector => ComplexVectorReplacements(input),
                MathBlockValueKind.Graph => GraphReplacements(input),
                _ => []
            });
    }

    private static IEnumerable<MathBlockValue> VectorReplacements(MathBlockValue input)
    {
        var values = input.AsVector().ToArray();
        var unit = input.Type.Unit;
        yield return MathBlockValue.Vector(Array.Empty<float>(), unit);
        yield return MathBlockValue.Vector(values.Select(static _ => 2f), unit);
        yield return MathBlockValue.Vector(values.Select(static _ => 0f), unit);
        yield return MathBlockValue.Vector(values.Select(static value => -value), unit);
        yield return MathBlockValue.Vector(Enumerable.Reverse(values), unit);
        yield return MathBlockValue.Vector(values.Select(static (_, index) => (float)(index % 3)), unit);
        yield return MathBlockValue.Vector(values.Select(static (_, index) => Specials[index % Specials.Length]), unit);
        yield return MathBlockValue.Vector(values.Select(static (_, index) => index % 2 == 0 ? 3.4e38f : -3.4e38f), unit);
        yield return MathBlockValue.Vector(values.Append(1f), unit);
        yield return MathBlockValue.Vector(values.SkipLast(1), unit);
        yield return MathBlockValue.Vector(Specials, unit);
        // Equal keys of both signs next to denormals: a sort keeps them in their order.
        yield return MathBlockValue.Vector([0f, -0f, 1.4e-45f, -0f, 0f, -1.4e-45f, 0f, -0f, 1.1754942e-38f, -0f], unit);
    }

    private static IEnumerable<MathBlockValue> BooleanVectorReplacements(MathBlockValue input)
    {
        var flags = input.AsBooleanVector().ToArray();
        yield return MathBlockValue.BooleanVector(Array.Empty<bool>());
        yield return MathBlockValue.BooleanVector(flags.Select(static _ => true));
        yield return MathBlockValue.BooleanVector(flags.Select(static _ => false));
        // Missing rows: an input that takes a presence vector sees gaps.
        yield return MathBlockValue.BooleanVector(flags.Select(static (_, index) => index % 3 != 1));
        yield return MathBlockValue.BooleanVector(flags.Append(true));
        yield return MathBlockValue.BooleanVector(flags.SkipLast(1));
    }

    private static IEnumerable<MathBlockValue> MatrixReplacements(MathBlockValue input)
    {
        var matrix = input.AsMatrix();
        var (rows, columns) = (matrix.Rows, matrix.Columns);
        var cells = rows * columns;
        MathBlockValue Filled(int height, int width, Func<int, float> cell) => MathBlockValue.Matrix(
            new MathBlockMatrix(height, width, Enumerable.Range(0, height * width).Select(cell)), input.Type.Unit);
        yield return Filled(rows, columns, static _ => 0f);
        yield return Filled(rows, columns, static _ => 1f);
        yield return Filled(rows, columns, static index => (index % 3) - 1f);
        yield return Filled(rows, columns, static index => Specials[index % Specials.Length]);
        yield return Filled(rows, columns, static index => index % 2 == 0 ? 3.4e38f : -3.4e38f);
        yield return Filled(columns, rows, index => index % cells);
        yield return Filled(rows + 1, columns, static index => index + 1f);
        yield return Filled(1, 1, static _ => 2f);
        // Symmetric with large entries, which the eigenvalue kernel scales.
        yield return Filled(rows, columns, index => 1.2e21f * (1 + index / Math.Max(1, columns) + index % Math.Max(1, columns)));
    }

    private static IEnumerable<MathBlockValue> ComplexVectorReplacements(MathBlockValue input)
    {
        var complex = input.AsComplexVector().ToArray();
        var complexUnit = input.Type.Unit;
        yield return MathBlockValue.ComplexVector(Array.Empty<Complex>(), complexUnit);
        yield return MathBlockValue.ComplexVector(complex.Select(static _ => new Complex(3.4e38f, -3.4e38f)), complexUnit);
        yield return MathBlockValue.ComplexVector(complex.Select(static _ => new Complex(-0.0f, 1.4e-45f)), complexUnit);
    }

    private static IEnumerable<MathBlockValue> GraphReplacements(MathBlockValue input)
    {
        var graph = input.AsGraph();
        var vertices = graph.VertexCount;
        yield return MathBlockValue.Graph(new MathBlockGraph(0, []), input.Type.Unit);
        yield return MathBlockValue.Graph(new MathBlockGraph(vertices, []), input.Type.Unit);
        yield return MathBlockValue.Graph(new MathBlockGraph(vertices + 1, graph), input.Type.Unit);
        yield return MathBlockValue.Graph(new MathBlockGraph(vertices, graph.Concat(graph)), input.Type.Unit);
        yield return MathBlockValue.Graph(
            new MathBlockGraph(vertices, graph.Select(static edge => edge with { Weight = 0f })), input.Type.Unit);
    }

    private static MathBlockValue Resize(MathBlockValue input, int length)
    {
        if (!input.IsValid)
            return input;
        if (input.Type.Kind == MathBlockValueKind.Vector)
        {
            var values = input.AsVector().ToArray();
            return MathBlockValue.Vector(
                Enumerable.Range(0, length).Select(index => values.Length == 0 ? index : values[index % values.Length]),
                input.Type.Unit);
        }

        if (input.Type.Kind == MathBlockValueKind.BooleanVector)
            return MathBlockValue.BooleanVector(Enumerable.Range(0, length).Select(static index => index % 3 != 0));
        return input;
    }
}
