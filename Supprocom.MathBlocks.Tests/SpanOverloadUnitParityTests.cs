using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Pins that the span overload EvaluateCoreCLR(ReadOnlySpan{MathBlockValue}, Span{float}, MathBlockDomainOptions) equals the allocating
/// EvaluateCoreCLR(IReadOnlyList{MathBlockValue}) for every operation that has a CoreCLR span kernel, on inputs that carry units, mix
/// units, are invalid, or have unequal vector lengths: the same exception (type and message), or the same validity, rows, non-converged
/// count and row bits.
/// </summary>
/// <remarks>
/// The span-kernel operations are found the way the contract finds them, MathBlockSpanKernels.Find(identity) then
/// MathBlockSpanKernels.FindWindow(operation), by reflection: the library has no InternalsVisibleTo (MathBlockIndependenceTests pins that).
/// The inputs are the operation's performance case and regression cases, with every vector extended by cycling to at least 128 rows when
/// all its vectors have one length. Unit patterns, with U and V each one of [1,0,0,0], [0,1,0,0], [1,1,0,0]:
/// P1 every vector and scalar has unit U; P2 vectors U, scalars dimensionless; P3 the first vector U, every other vector V (V differs from U);
/// P4 the first input of P1 replaced by an invalid value of its type; P5 the second vector one row shorter (dimensionless, and with each U).
/// P0 is the dimensionless input as extended.
/// </remarks>
public sealed class SpanOverloadUnitParityTests(ITestOutputHelper output)
{
    private const int MinimumRows = 128;
    private const int MinimumBuffer = 4_096;
    private const int ReportedFailures = 60;
    private const string DigestVariable = "MATHBLOCKS_SPAN_PARITY_TSV";
    private const string RefusalMessage = "The operation does not return a vector or a Boolean vector.";

    private static readonly Type ContextType = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockDomainContext", throwOnError: true)!;

    private static readonly MethodInfo EvaluateWithContext = typeof(MathBlockOperation).GetMethod(
        "Evaluate",
        BindingFlags.Instance | BindingFlags.NonPublic,
        null,
        [typeof(IReadOnlyList<MathBlockValue>), ContextType],
        null)!;

    private static readonly PropertyInfo NonConvergedProperty = ContextType.GetProperty("NonConverged", BindingFlags.Instance | BindingFlags.NonPublic)!;

    private static readonly Type KernelsType = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockSpanKernels", throwOnError: true)!;

    private static readonly MethodInfo FindKernel = KernelsType.GetMethod("Find", BindingFlags.Static | BindingFlags.NonPublic, null, [typeof(string)], null)!;

    private static readonly MethodInfo FindWindowKernel = KernelsType.GetMethod("FindWindow", BindingFlags.Static | BindingFlags.NonPublic, null, [typeof(MathBlockOperation)], null)!;

    private static readonly FieldInfo OperationField = typeof(MathBlockCudaOperationContract).GetField("operation", BindingFlags.Instance | BindingFlags.NonPublic)!;

    private static readonly MathBlockUnit[] Units =
    [
        Unit(1, 0),
        Unit(0, 1),
        Unit(1, 1)
    ];

    private static readonly string[] UnitNames = ["u1000", "u0100", "u1100"];

    /// <summary>Verifies the span overload equals the allocating evaluation on units, unit mismatches, invalid and unequal inputs.</summary>
    [Fact]
    public void SpanOverloadEqualsEvaluateForUnitsMismatchesAndInvalidInputs()
    {
        var failures = new List<string>();
        var covered = new SortedSet<string>(StringComparer.Ordinal);
        var comparisons = 0;
        var digestPath = Environment.GetEnvironmentVariable(DigestVariable);
        var digest = string.IsNullOrEmpty(digestPath) ? null : new DigestLines();
        foreach (var (contract, operation) in SpanOperations(failures))
        {
            covered.Add(operation.Identity);
            foreach (var (baseName, baseInputs) in BaseCases(operation))
            {
                foreach (var (patternName, inputs) in Patterns(baseInputs))
                {
                    comparisons++;
                    var label = $"{operation.Identity}/{baseName}/{patternName}";
                    var failure = Check(contract, operation, label, inputs, digest);
                    if (failure is not null)
                        failures.Add(failure);
                }
            }
        }

        digest?.Write(digestPath!);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"span-kernel operations: {covered.Count}, comparisons: {comparisons}"));
        foreach (var identity in covered)
            output.WriteLine("  " + identity);
        Assert.True(covered.Count > 0, "no operation has a span kernel");
        Assert.True(failures.Count == 0, string.Create(CultureInfo.InvariantCulture, $"{failures.Count} failures:{Environment.NewLine}") + string.Join(Environment.NewLine, failures.Take(ReportedFailures)));
    }

    private static string Name(MathBlockUnit unit) => UnitNames[Array.IndexOf(Units, unit)];

    private static MathBlockUnit Unit(int first, int second) =>
        new(new MathRational(first), new MathRational(second), default, default);

    private static List<(MathBlockCudaOperationContract Contract, MathBlockOperation Operation)> SpanOperations(List<string> failures)
    {
        var found = new List<(MathBlockCudaOperationContract, MathBlockOperation)>();
        foreach (var catalogOperation in MathBlockCatalog.Standard.Operations)
        {
            MathBlockCudaOperationContract contract;
            try
            {
                contract = MathBlockCudaDeviceModule.GetOperation(catalogOperation.Identity);
            }
            catch (KeyNotFoundException exception)
            {
                failures.Add($"{catalogOperation.Identity}: no contract ({exception.Message})");
                continue;
            }

            var operation = (MathBlockOperation)OperationField.GetValue(contract)!;
            var kernel = FindKernel.Invoke(null, [operation.Identity]) ?? FindWindowKernel.Invoke(null, [operation]);
            if (kernel is not null)
                found.Add((contract, operation));
        }

        return found;
    }

    private static IEnumerable<(string Name, MathBlockValue[] Inputs)> BaseCases(MathBlockOperation operation)
    {
        yield return ("performance", Extend(operation.PerformanceCase.Inputs.ToArray()));
        for (var index = 0; index < operation.RegressionCases.Count; index++)
        {
            yield return (
                string.Create(CultureInfo.InvariantCulture, $"regression-{index}"),
                Extend(operation.RegressionCases[index].Inputs.ToArray()));
        }
    }

    private static bool IsSeries(MathBlockValue value) =>
        value.IsValid && value.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector;

    private static int SeriesLength(MathBlockValue value) =>
        value.Type.Kind == MathBlockValueKind.Vector ? value.AsVector().Count : value.AsBooleanVector().Count;

    // Every vector of the inputs cycled to MinimumRows rows when they all have one shorter length.
    private static MathBlockValue[] Extend(MathBlockValue[] inputs)
    {
        var lengths = inputs.Where(IsSeries).Select(SeriesLength).Distinct().ToArray();
        if (lengths.Length != 1 || lengths[0] < 1 || lengths[0] >= MinimumRows)
            return inputs;
        return [.. inputs.Select(value => IsSeries(value) ? Cycle(value, MinimumRows) : value)];
    }

    private static MathBlockValue Cycle(MathBlockValue value, int rows)
    {
        if (value.Type.Kind == MathBlockValueKind.Vector)
        {
            var source = value.AsVector().ToArray();
            return MathBlockValue.Vector(Enumerable.Range(0, rows).Select(index => source[index % source.Length]), value.Type.Unit);
        }

        var flags = value.AsBooleanVector().ToArray();
        return MathBlockValue.BooleanVector(Enumerable.Range(0, rows).Select(index => flags[index % flags.Length]));
    }

    private static IEnumerable<(string Name, MathBlockValue[] Inputs)> Patterns(MathBlockValue[] baseInputs)
    {
        var seriesCount = baseInputs.Count(IsSeries);
        var vectorCount = baseInputs.Count(static value => value.IsValid && value.Type.Kind == MathBlockValueKind.Vector);
        yield return ("P0", baseInputs);
        if (seriesCount >= 2)
            yield return ("P5-dimensionless", Shorten(baseInputs));
        foreach (var unit in Units)
        {
            var p1 = Retag(baseInputs, _ => unit, unit);
            yield return ($"P1-{Name(unit)}", p1);
            yield return ($"P2-{Name(unit)}", Retag(baseInputs, _ => unit, default));
            if (p1.Length > 0 && p1[0].IsValid)
            {
                var invalid = p1.ToArray();
                invalid[0] = MathBlockValue.Invalid(invalid[0].Type, "pinned reason");
                yield return ($"P4-{Name(unit)}", invalid);
            }

            if (seriesCount >= 2)
                yield return ($"P5-{Name(unit)}", Shorten(p1));
            if (vectorCount < 2)
                continue;
            foreach (var other in Units)
            {
                if (other == unit)
                    continue;
                yield return ($"P3-{Name(unit)}-{Name(other)}", Retag(baseInputs, ordinal => ordinal == 0 ? unit : other, default));
            }
        }
    }

    // Vectors take the unit chosen by their ordinal among the vectors, scalars take scalarUnit; every other kind is unchanged.
    private static MathBlockValue[] Retag(MathBlockValue[] inputs, Func<int, MathBlockUnit> vectorUnit, MathBlockUnit scalarUnit)
    {
        var result = new MathBlockValue[inputs.Length];
        var ordinal = 0;
        for (var index = 0; index < inputs.Length; index++)
        {
            var value = inputs[index];
            result[index] = value switch
            {
                { IsValid: false } => value,
                { Type.Kind: MathBlockValueKind.Vector } => MathBlockValue.Vector(value.AsVector().ToArray(), vectorUnit(ordinal++)),
                { Type.Kind: MathBlockValueKind.Scalar } => MathBlockValue.Scalar(value.AsScalar(), scalarUnit),
                _ => value
            };
        }

        return result;
    }

    // The second vector or Boolean vector input without its last row.
    private static MathBlockValue[] Shorten(MathBlockValue[] inputs)
    {
        var result = inputs.ToArray();
        var seen = 0;
        for (var index = 0; index < result.Length; index++)
        {
            if (!IsSeries(result[index]) || seen++ != 1)
                continue;
            var value = result[index];
            result[index] = value.Type.Kind == MathBlockValueKind.Vector
                ? MathBlockValue.Vector(value.AsVector().ToArray().Take(value.AsVector().Count - 1), value.Type.Unit)
                : MathBlockValue.BooleanVector(value.AsBooleanVector().ToArray().Take(value.AsBooleanVector().Count - 1));
            break;
        }

        return result;
    }

    private static string? Check(MathBlockCudaOperationContract contract, MathBlockOperation operation, string label, MathBlockValue[] inputs, DigestLines? digest)
    {
        MathBlockValue expected = default;
        var expectedError = Record.Exception(() => { expected = contract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs); });
        var vectorKind = expectedError is null && expected.IsValid && expected.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector;
        var buffer = new float[vectorKind ? expected.Type.Rows : Math.Max(MinimumBuffer, 2 * inputs.Max(static input => input.Type.Rows))];
        MathBlockEvaluation actual = default;
        var actualError = Record.Exception(() => { actual = contract.EvaluateCoreCLR(inputs, buffer, MathBlockDomainOptions.Default); });
        digest?.Add(operation, label, inputs, (expectedError, expected), (actualError, actual, buffer));
        if (expectedError is not null)
            return SameException(label, expectedError, actualError);
        if (expected.IsValid && expected.Type.Kind is not (MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector))
            return actualError is InvalidOperationException && string.Equals(actualError.Message, RefusalMessage, StringComparison.Ordinal)
                ? null
                : $"{label}: a {expected.Type.Kind} result gave {actualError?.GetType().Name ?? "no exception"}";
        if (actualError is not null)
            return $"{label}: Evaluate returned, the span overload threw {actualError.GetType().Name}: {actualError.Message}";
        return CompareResult(operation, label, inputs, expected, actual, buffer);
    }

    private static string? SameException(string label, Exception expected, Exception? actual)
    {
        if (actual is null)
            return $"{label}: Evaluate threw {expected.GetType().Name}: {expected.Message}; the span overload returned";
        return actual.GetType() == expected.GetType() && string.Equals(actual.Message, expected.Message, StringComparison.Ordinal)
            ? null
            : $"{label}: Evaluate threw {expected.GetType().Name}: {expected.Message}; the span overload threw {actual.GetType().Name}: {actual.Message}";
    }

    private static string? CompareResult(MathBlockOperation operation, string label, MathBlockValue[] inputs, MathBlockValue expected, MathBlockEvaluation actual, float[] buffer)
    {
        var nonConverged = NonConvergedOf(operation, inputs);
        if (actual.IsValid != expected.IsValid)
            return $"{label}: Valid {actual.IsValid}, Evaluate {expected.IsValid}";
        if (actual.Rows != expected.Type.Rows)
            return string.Create(CultureInfo.InvariantCulture, $"{label}: Rows {actual.Rows}, Evaluate {expected.Type.Rows}");
        if (actual.NonConvergedCount != nonConverged)
            return string.Create(CultureInfo.InvariantCulture, $"{label}: non-converged {actual.NonConvergedCount}, Evaluate {nonConverged}");
        if (!expected.IsValid)
            return null;
        var rows = expected.Type.Kind == MathBlockValueKind.Vector
            ? expected.AsVector().ToArray()
            : [.. expected.AsBooleanVector().ToArray().Select(static flag => flag ? 1f : 0f)];
        for (var row = 0; row < rows.Length; row++)
        {
            if (BitConverter.SingleToInt32Bits(rows[row]) != BitConverter.SingleToInt32Bits(buffer[row]))
                return string.Create(CultureInfo.InvariantCulture, $"{label}: row {row} is {buffer[row]:R}, Evaluate gave {rows[row]:R}");
        }

        return null;
    }

    private static long NonConvergedOf(MathBlockOperation operation, MathBlockValue[] inputs)
    {
        var context = Activator.CreateInstance(ContextType, BindingFlags.Instance | BindingFlags.NonPublic, null, [MathBlockDomainOptions.Default, true], CultureInfo.InvariantCulture)!;
        _ = EvaluateWithContext.Invoke(operation, [inputs, context]);
        return (long)NonConvergedProperty.GetValue(context)!;
    }

    // One TSV line per comparison for the span overload and for the allocating Evaluate, for diffing two builds of the library.
    private sealed class DigestLines
    {
        private readonly List<string> span = [];
        private readonly List<string> evaluate = [];

        public void Add(
            MathBlockOperation operation,
            string label,
            MathBlockValue[] inputs,
            (Exception? Error, MathBlockValue Value) expected,
            (Exception? Error, MathBlockEvaluation Result, float[] Buffer) actual)
        {
            var key = operation.Identity + "\t" + label + "\t";
            if (expected.Error is not null)
                evaluate.Add(key + Outcome(expected.Error) + "\t-\t-\t-\t-");
            else
            {
                float[] rows = expected.Value.Type.Kind switch
                {
                    MathBlockValueKind.Vector => expected.Value.AsVector().ToArray(),
                    MathBlockValueKind.BooleanVector => [.. expected.Value.AsBooleanVector().ToArray().Select(static flag => flag ? 1f : 0f)],
                    _ => []
                };
                var isSeries = expected.Value.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector;
                var bits = expected.Value.IsValid && isSeries ? Sha(rows) : "-";
                evaluate.Add(key + Line("ok", expected.Value.Type.Rows, expected.Value.IsValid, NonConvergedOf(operation, inputs), bits));
            }

            if (actual.Error is not null)
                span.Add(key + Outcome(actual.Error) + "\t-\t-\t-\t-");
            else
            {
                var count = Math.Min(actual.Result.Rows, actual.Buffer.Length);
                var bits = actual.Result.IsValid ? Sha(actual.Buffer.AsSpan(0, count)) : "-";
                span.Add(key + Line("ok", actual.Result.Rows, actual.Result.IsValid, actual.Result.NonConvergedCount, bits));
            }
        }

        public void Write(string path)
        {
            span.Sort(StringComparer.Ordinal);
            evaluate.Sort(StringComparer.Ordinal);
            File.WriteAllLines(path, span);
            File.WriteAllLines(path + ".evaluate.tsv", evaluate);
        }

        private static string Outcome(Exception error) =>
            "throw:" + error.GetType().FullName + ":" + error.Message.Replace('\t', ' ').Replace('\r', ' ').Replace('\n', ' ');

        private static string Line(string outcome, int rows, bool valid, long nonConverged, string bits) =>
            string.Create(CultureInfo.InvariantCulture, $"{outcome}\t{rows}\t{(valid ? 1 : 0)}\t{nonConverged}\t{bits}");

        private static string Sha(ReadOnlySpan<float> values) =>
            Convert.ToHexStringLower(SHA256.HashData(MemoryMarshal.AsBytes(values)));
    }
}
