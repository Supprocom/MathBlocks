using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Pins that both CoreCLR span overloads of <see cref="MathBlockCudaOperationContract.EvaluateCoreCLR(ReadOnlySpan{MathBlockValue}, Span{float}, MathBlockDomainOptions)"/>
/// and <see cref="MathBlockCudaOperationContract.EvaluateCoreCLR(ReadOnlySpan{MathBlockValue}, Span{float}, Span{bool}, MathBlockDomainOptions)"/>
/// equal the allocating evaluation bit for bit for every operation with a span kernel across PatternResearcher's unit classes,
/// binary unit pairs (including mismatches), invalid arguments in every argument position, unequal series lengths, BooleanVector
/// outputs, and all eight PatternResearcher default window widths, and enumerates catalog span-evaluator coverage.
/// </summary>
public sealed class SpanOverloadUnitParityTests(ITestOutputHelper output)
{
    private const int MinimumRows = 128;
    private const int MinimumBuffer = 4_096;
    private const int ReportedFailures = 60;
    private const string DigestVariable = "MATHBLOCKS_SPAN_PARITY_TSV";
    private const string CoverageVariable = "MATHBLOCKS_SPAN_COVERAGE_TSV";
    private const string RefusalMessage = "The operation does not return a vector or a Boolean vector.";
    private const string ElementwisePrefix = "elementwise.";

    private static readonly int[] PrWindowWidths = [3, 5, 8, 13, 21, 34, 55, 89, 129];

    private static readonly Type ContextType = typeof(MathBlockOperation).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockDomainContext", throwOnError: true)!;

    private static readonly MethodInfo EvaluateWithContext = typeof(MathBlockOperation).GetMethod(
        "Evaluate",
        BindingFlags.Instance | BindingFlags.NonPublic,
        null,
        [typeof(IReadOnlyList<MathBlockValue>), ContextType],
        null)!;

    private static readonly PropertyInfo NonConvergedProperty = ContextType
        .GetProperty("NonConverged", BindingFlags.Instance | BindingFlags.NonPublic)!;

    private static readonly Type KernelsType = typeof(MathBlockOperation).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockSpanKernels", throwOnError: true)!;

    private static readonly MethodInfo FindKernel = KernelsType.GetMethod(
        "Find", BindingFlags.Static | BindingFlags.NonPublic, null, [typeof(string)], null)!;

    private static readonly MethodInfo FindWindowKernel = KernelsType.GetMethod(
        "FindWindow", BindingFlags.Static | BindingFlags.NonPublic, null, [typeof(MathBlockOperation)], null)!;

    private static readonly MethodInfo FindRowKernel = KernelsType.GetMethod(
        "FindRows", BindingFlags.Static | BindingFlags.NonPublic, null, [typeof(string)], null)!;

    private static readonly Type WindowBlocksType = typeof(MathBlockOperation).Assembly
        .GetType("Supprocom.MathBlocks.WindowMathBlocks", throwOnError: true)!;

    private static readonly MethodInfo TryGetWindowEntry = WindowBlocksType
        .GetMethod("TryGetEntry", BindingFlags.Static | BindingFlags.NonPublic)!;

    private static readonly Type WindowMaskedBlocksType = typeof(MathBlockOperation).Assembly
        .GetType("Supprocom.MathBlocks.WindowMaskedMathBlocks", throwOnError: true)!;

    private static readonly MethodInfo? TryGetWindowMaskedEntry = WindowMaskedBlocksType
        .GetMethod("TryGetEntry", BindingFlags.Static | BindingFlags.NonPublic);

    private static readonly FieldInfo OperationField = typeof(MathBlockCudaOperationContract)
        .GetField("operation", BindingFlags.Instance | BindingFlags.NonPublic)!;

    private static readonly MathBlockUnit[] NonDimensionlessUnits =
    [
        Unit(1, 0),
        Unit(0, 1),
        Unit(1, 1)
    ];

    private static readonly MathBlockUnit[] AllUnits =
    [
        default,
        Unit(1, 0),
        Unit(0, 1),
        Unit(1, 1)
    ];

    private static readonly string[] AllUnitNames = ["dim", "u1000", "u0100", "u1100"];

    /// <summary>
    /// Machine-verifies the catalog's Vector and BooleanVector operations and classifies which operations take the single
    /// span path in <c>0.7.3-local.3</c> versus <c>TEMPORARY-FALLBACK</c>, and verifies non-series operations refuse the span overload.
    /// </summary>
    [Fact]
    public void CatalogVectorAndBooleanVectorSpanCoverageIsExact()
    {
        var tsv = new StringBuilder("identity\toutput_kind\tlocal3_span_route\tlocal3_row_valid_route\n");
        var total = 0;
        var nonSeries = 0;
        var seriesTotal = 0;
        var spanCovered = 0;
        var spanFallback = 0;
        var rowCovered = 0;
        var rowFallback = 0;
        var buffer = new float[64];

        foreach (var catalogOp in MathBlockCatalog.Standard.Operations.OrderBy(static op => op.Identity, StringComparer.Ordinal))
        {
            total++;
            var contract = MathBlockCudaDeviceModule.GetOperation(catalogOp.Identity);
            var internalOp = (MathBlockOperation)OperationField.GetValue(contract)!;
            var hasSpan = (FindKernel.Invoke(null, [internalOp.Identity]) ?? FindWindowKernel.Invoke(null, [internalOp])) is not null;
            var hasRow = FindRowKernel.Invoke(null, [internalOp.Identity]) is not null;
            var kind = ResolveCatalogOutputKind(internalOp);
            var isElementwiseForm = internalOp.Identity.StartsWith(ElementwisePrefix, StringComparison.Ordinal);

            if (kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector)
            {
                seriesTotal++;
                if (hasSpan)
                    spanCovered++;
                else
                    spanFallback++;
                if (isElementwiseForm)
                {
                    if (hasRow)
                        rowCovered++;
                    else
                        rowFallback++;
                }

                var spanRoute = hasSpan ? "span-kernel" : "TEMPORARY-FALLBACK";
                var rowRoute = !isElementwiseForm ? "not-elementwise-form" : hasRow ? "span-row-kernel" : "TEMPORARY-FALLBACK";
                tsv.Append(internalOp.Identity).Append('\t').Append(kind).Append('\t').Append(spanRoute).Append('\t').Append(rowRoute).Append('\n');
            }
            else
            {
                nonSeries++;
                Assert.False(hasSpan, $"{internalOp.Identity} returns {kind} but registered a SpanKernel.");
                Assert.False(hasRow, $"{internalOp.Identity} returns {kind} but registered a SpanRowKernel.");
                var validCase = internalOp.RegressionCases.FirstOrDefault(static item => item.Expected.IsValid);
                if (validCase is not null)
                {
                    var error = Assert.Throws<InvalidOperationException>(() =>
                        contract.EvaluateCoreCLR(validCase.Inputs.ToArray(), buffer, MathBlockDomainOptions.Default));
                    Assert.Equal(RefusalMessage, error.Message);
                }
            }
        }

        var coveragePath = Environment.GetEnvironmentVariable(CoverageVariable);
        if (!string.IsNullOrEmpty(coveragePath))
            File.WriteAllText(coveragePath, tsv.ToString());

        output.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"catalog={total} non_series={nonSeries} series={seriesTotal} span_kernel={spanCovered} temporary_fallback={spanFallback} row_valid_kernel={rowCovered} row_valid_fallback={rowFallback}"));
        Assert.Equal(675, total);
        Assert.Equal(240, nonSeries);
        Assert.Equal(435, seriesTotal);
        Assert.Equal(435, spanCovered);
        Assert.Equal(0, spanFallback);
        Assert.Equal(53, rowCovered);
        Assert.Equal(0, rowFallback);
    }

    /// <summary>Verifies both span overloads equal the allocating evaluation on units, unit mismatches, invalid positions, unequal lengths and PR widths.</summary>
    [Fact]
    public void SpanOverloadEqualsEvaluateForUnitsMismatchesAndInvalidInputs()
    {
        var failures = new List<string>();
        var covered = new SortedSet<string>(StringComparer.Ordinal);
        var rowCovered = 0;
        var comparisons = 0;
        var digestPath = Environment.GetEnvironmentVariable(DigestVariable);
        var digest = string.IsNullOrEmpty(digestPath) ? null : new DigestLines();
        foreach (var (contract, operation, hasRowKernel) in SpanOperations(failures))
        {
            covered.Add(operation.Identity);
            if (hasRowKernel)
                rowCovered++;
            foreach (var (baseName, baseInputs, widthSweep) in BaseCases(operation))
            {
                var patterns = widthSweep ? WidthSweepPatterns(operation, baseInputs) : Patterns(operation, baseInputs);
                foreach (var (patternName, inputs) in patterns)
                {
                    comparisons++;
                    var label = $"{operation.Identity}/{baseName}/{patternName}";
                    var failure = Check(contract, operation, label, inputs, digest);
                    if (failure is not null)
                        failures.Add(failure);
                    if (!hasRowKernel)
                        continue;
                    comparisons++;
                    var rowFailure = CheckRowValid(contract, operation, "rowvalid:" + label, inputs, digest);
                    if (rowFailure is not null)
                        failures.Add(rowFailure);
                }
            }
        }

        digest?.Write(digestPath!);
        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"span-kernel operations: {covered.Count}, row-valid operations: {rowCovered}, comparisons: {comparisons}"));
        Assert.Equal(435, covered.Count);
        Assert.Equal(53, rowCovered);
        Assert.True(failures.Count == 0, string.Create(CultureInfo.InvariantCulture, $"{failures.Count} failures:{Environment.NewLine}") + string.Join(Environment.NewLine, failures.Take(ReportedFailures)));
    }

    private static MathBlockValueKind ResolveCatalogOutputKind(MathBlockOperation operation) =>
        operation.RegressionCases.Count > 0
            ? operation.RegressionCases[0].Expected.Type.Kind
            : operation.ResolveOutputType(operation.PerformanceCase.Inputs.Select(static input => input.Type).ToArray()).Kind;

    private static string Name(MathBlockUnit unit) => AllUnitNames[Array.IndexOf(AllUnits, unit)];

    private static MathBlockUnit Unit(int first, int second) =>
        new(new MathRational(first), new MathRational(second), default, default);

    private static List<(MathBlockCudaOperationContract Contract, MathBlockOperation Operation, bool HasRowKernel)> SpanOperations(List<string> failures)
    {
        var found = new List<(MathBlockCudaOperationContract, MathBlockOperation, bool)>();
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
            var kind = ResolveCatalogOutputKind(operation);
            var isElementwiseForm = operation.Identity.StartsWith(ElementwisePrefix, StringComparison.Ordinal);
            if (kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector)
                found.Add((contract, operation, isElementwiseForm));
        }

        return found;
    }

    private static bool TryWindowWidthIndex(MathBlockOperation operation, out int widthIndex, out bool hasFill, out bool isMasked)
    {
        var args = new object?[] { operation, null, false };
        if ((bool)TryGetWindowEntry.Invoke(null, args)!)
        {
            var validity = (bool)args[2]!;
            hasFill = !validity;
            widthIndex = validity ? operation.Arity - 1 : operation.Arity - 2;
            isMasked = false;
            return true;
        }

        if (TryGetWindowMaskedEntry is not null)
        {
            var maskedArgs = new object?[] { operation, null, false };
            if ((bool)TryGetWindowMaskedEntry.Invoke(null, maskedArgs)!)
            {
                var validity = (bool)maskedArgs[2]!;
                hasFill = !validity;
                widthIndex = validity ? operation.Arity - 2 : operation.Arity - 3;
                isMasked = true;
                return true;
            }
        }
        else if (operation.Identity.StartsWith("window-masked.", StringComparison.Ordinal) ||
                 operation.Identity.StartsWith("window-masked-valid.", StringComparison.Ordinal))
        {
            var validity = operation.Identity.StartsWith("window-masked-valid.", StringComparison.Ordinal);
            hasFill = !validity;
            widthIndex = validity ? operation.Arity - 2 : operation.Arity - 3;
            isMasked = true;
            return true;
        }

        widthIndex = -1;
        hasFill = false;
        isMasked = false;
        return false;
    }

    private static IEnumerable<(string Name, MathBlockValue[] Inputs, bool WidthSweep)> BaseCases(MathBlockOperation operation)
    {
        var perf = Extend(operation.PerformanceCase.Inputs.ToArray());
        yield return ("performance", perf, false);
        for (var index = 0; index < operation.RegressionCases.Count; index++)
        {
            yield return (
                string.Create(CultureInfo.InvariantCulture, $"regression-{index}"),
                Extend(operation.RegressionCases[index].Inputs.ToArray()),
                false);
        }

        if (!TryWindowWidthIndex(operation, out var widthIndex, out _, out var isMasked) || widthIndex < 0 || widthIndex >= perf.Length)
            yield break;
        foreach (var width in PrWindowWidths)
        {
            var copy = perf.ToArray();
            copy[widthIndex] = MathBlockValue.Scalar(width);
            if (isMasked)
            {
                copy[widthIndex + 1] = MathBlockValue.Scalar(Math.Min(2, width - 1));
                var presenceIndex = Array.FindLastIndex(copy, static item => item.Type.Kind == MathBlockValueKind.BooleanVector);
                if (presenceIndex >= 1)
                {
                    var len = copy[presenceIndex].AsBooleanVector().Count;
                    var gapped = new bool[len];
                    for (var r = 0; r < len; r++)
                        gapped[r] = (r % 7) != 3;
                    copy[presenceIndex] = MathBlockValue.BooleanVector(gapped);
                }
            }

            yield return (string.Create(CultureInfo.InvariantCulture, $"pr-w{width}"), copy, true);
        }
    }

    private static bool IsSeries(MathBlockValue value) =>
        value.IsValid && value.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector;

    private static int SeriesLength(MathBlockValue value) =>
        value.Type.Kind == MathBlockValueKind.Vector ? value.AsVector().Count : value.AsBooleanVector().Count;

    private static MathBlockValue[] Extend(MathBlockValue[] inputs)
    {
        var lengths = inputs.Where(IsSeries).Select(SeriesLength).Distinct().ToArray();
        if (lengths.Length != 1 || lengths[0] < 1 || lengths[0] >= MinimumRows)
            return inputs;
        return [.. inputs.Select(static value => IsSeries(value) ? Cycle(value, MinimumRows) : value)];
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

    private static IEnumerable<(string Name, MathBlockValue[] Inputs)> WidthSweepPatterns(MathBlockOperation operation, MathBlockValue[] baseInputs)
    {
        yield return ("P0", baseInputs);
        for (var pos = 0; pos < baseInputs.Length; pos++)
        {
            if (baseInputs[pos].IsValid)
                yield return (string.Create(CultureInfo.InvariantCulture, $"P4-dim-arg{pos}"), WithInvalidAt(baseInputs, pos));
        }

        foreach (var unit in NonDimensionlessUnits)
        {
            if (TryBuildValidUnitInputs(operation, baseInputs, _ => unit, out var validUnit))
            {
                yield return ($"P6-{Name(unit)}", validUnit);
                for (var pos = 0; pos < validUnit.Length; pos++)
                {
                    if (validUnit[pos].IsValid)
                        yield return (string.Create(CultureInfo.InvariantCulture, $"P4-{Name(unit)}-arg{pos}"), WithInvalidAt(validUnit, pos));
                }
            }
        }
    }

    private static IEnumerable<(string Name, MathBlockValue[] Inputs)> Patterns(MathBlockOperation operation, MathBlockValue[] baseInputs)
    {
        var seriesCount = baseInputs.Count(IsSeries);
        var vectorCount = baseInputs.Count(static value => value.IsValid && value.Type.Kind == MathBlockValueKind.Vector);
        yield return ("P0", baseInputs);
        for (var pos = 0; pos < baseInputs.Length; pos++)
        {
            if (baseInputs[pos].IsValid)
                yield return (string.Create(CultureInfo.InvariantCulture, $"P4-dim-arg{pos}"), WithInvalidAt(baseInputs, pos));
        }

        if (seriesCount >= 2)
            yield return ("P5-dimensionless", Shorten(baseInputs));
        if (vectorCount >= 2 && TryEmptyFirstVector(baseInputs, out var emptyFirstDim))
            yield return ("P5-empty0-dimensionless", emptyFirstDim);

        foreach (var unit in NonDimensionlessUnits)
        {
            var p1 = Retag(baseInputs, _ => unit, unit);
            yield return ($"P1-{Name(unit)}", p1);
            yield return ($"P2-{Name(unit)}", Retag(baseInputs, _ => unit, default));
            var invalidBase = TryBuildValidUnitInputs(operation, baseInputs, _ => unit, out var validUnit) ? validUnit : p1;
            if (ReferenceEquals(invalidBase, validUnit))
                yield return ($"P6-{Name(unit)}", validUnit);
            for (var pos = 0; pos < invalidBase.Length; pos++)
            {
                if (invalidBase[pos].IsValid)
                    yield return (string.Create(CultureInfo.InvariantCulture, $"P4-{Name(unit)}-arg{pos}"), WithInvalidAt(invalidBase, pos));
            }

            if (seriesCount >= 2)
                yield return ($"P5-{Name(unit)}", Shorten(invalidBase));
            if (vectorCount >= 2 && TryEmptyFirstVector(invalidBase, out var emptyFirstUnit))
                yield return ($"P5-empty0-{Name(unit)}", emptyFirstUnit);
        }

        if (vectorCount < 2)
            yield break;
        foreach (var firstUnit in AllUnits)
        {
            foreach (var secondUnit in AllUnits)
            {
                if (firstUnit == secondUnit)
                    continue;
                Func<int, MathBlockUnit> pick = ordinal => ordinal == 0 ? firstUnit : secondUnit;
                yield return ($"P3-{Name(firstUnit)}-{Name(secondUnit)}", Retag(baseInputs, pick, default));
                if (TryBuildValidUnitInputs(operation, baseInputs, pick, out var validPair))
                    yield return ($"P3v-{Name(firstUnit)}-{Name(secondUnit)}", validPair);
            }
        }
    }

    private static MathBlockValue[] WithInvalidAt(MathBlockValue[] inputs, int position)
    {
        var copy = inputs.ToArray();
        copy[position] = MathBlockValue.Invalid(copy[position].Type, "pinned reason");
        return copy;
    }

    // Tags vector inputs according to vectorUnit while leaving parameter/width scalars dimensionless, then probes candidate
    // fill units when the operation has a trailing fill scalar so valid unit-bearing window and elementwise forms execute.
    private static bool TryBuildValidUnitInputs(
        MathBlockOperation operation,
        MathBlockValue[] baseInputs,
        Func<int, MathBlockUnit> vectorUnit,
        out MathBlockValue[] resolved)
    {
        var candidate = Retag(baseInputs, vectorUnit, default);
        var types = candidate.Select(static item => item.Type).ToArray();
        if (CanResolve(operation, types))
        {
            resolved = candidate;
            return true;
        }

        var hasTrailingFill = operation.Identity.StartsWith(ElementwisePrefix, StringComparison.Ordinal) ||
            (TryWindowWidthIndex(operation, out _, out var windowFill, out _) && windowFill) ||
            operation.Identity.EndsWith("-masked@1", StringComparison.Ordinal);
        if (hasTrailingFill && candidate.Length > 0 && candidate[^1] is { IsValid: true, Type.Kind: MathBlockValueKind.Scalar })
        {
            var fillValue = candidate[^1].AsScalar();
            foreach (var fillUnit in ProbeFillUnits())
            {
                types[^1] = MathBlockType.Scalar(fillUnit);
                if (!CanResolve(operation, types))
                    continue;
                candidate[^1] = MathBlockValue.Scalar(fillValue, fillUnit);
                resolved = candidate;
                return true;
            }
        }

        resolved = [];
        return false;
    }

    private static IEnumerable<MathBlockUnit> ProbeFillUnits()
    {
        foreach (var unit in NonDimensionlessUnits)
        {
            yield return unit;
            yield return unit.Multiply(unit);
            yield return MathBlockUnit.Dimensionless.Divide(unit);
            yield return unit.Pow(new MathRational(1, 2));
            yield return unit.Pow(new MathRational(1, 3));
            yield return unit.Pow(new MathRational(3));
            foreach (var other in NonDimensionlessUnits)
            {
                yield return unit.Multiply(other);
                yield return unit.Divide(other);
            }
        }
    }

    private static bool CanResolve(MathBlockOperation operation, MathBlockType[] types) =>
        Record.Exception(() => { _ = operation.ResolveOutputType(types); }) is null;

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

    private static bool TryEmptyFirstVector(MathBlockValue[] inputs, out MathBlockValue[] emptied)
    {
        for (var index = 0; index < inputs.Length; index++)
        {
            if (inputs[index] is { IsValid: true, Type.Kind: MathBlockValueKind.Vector } first && first.AsVector().Count > 0)
            {
                emptied = inputs.ToArray();
                emptied[index] = MathBlockValue.Vector([], first.Type.Unit);
                return true;
            }
        }

        emptied = [];
        return false;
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

    private static string? CheckRowValid(MathBlockCudaOperationContract contract, MathBlockOperation operation, string label, MathBlockValue[] inputs, DigestLines? digest)
    {
        MathBlockValue expected = default;
        var expectedError = Record.Exception(() => { expected = contract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs); });
        MathBlockValue expectedValid = default;
        if (expectedError is null && expected.IsValid)
        {
            var siblingIdentity = "elementwise-valid." + operation.Identity[ElementwisePrefix.Length..];
            var sibling = MathBlockCatalog.Standard.Get(siblingIdentity[..^2], 1);
            expectedValid = sibling.Evaluate(inputs[..^1]);
        }

        var capacity = expectedError is null && expected.IsValid
            ? expected.Type.Rows
            : Math.Max(MinimumBuffer, 2 * inputs.Max(static input => input.Type.Rows));
        var buffer = new float[capacity];
        var rowValid = new bool[capacity];
        MathBlockEvaluation actual = default;
        var actualError = Record.Exception(() => { actual = contract.EvaluateCoreCLR(inputs, buffer, rowValid, MathBlockDomainOptions.Default); });
        digest?.AddRowValid(operation, label, inputs, (expectedError, expected, expectedValid), (actualError, actual, buffer, rowValid));
        if (expectedError is not null)
            return SameException(label, expectedError, actualError);
        if (actualError is not null)
            return $"{label}: Evaluate returned, the rowValid span overload threw {actualError.GetType().Name}: {actualError.Message}";
        var valueFailure = CompareResult(operation, label, inputs, expected, actual, buffer);
        if (valueFailure is not null || !expected.IsValid)
            return valueFailure;
        var flags = expectedValid.AsBooleanVector();
        for (var row = 0; row < flags.Count; row++)
        {
            if (flags[row] != rowValid[row])
                return string.Create(CultureInfo.InvariantCulture, $"{label}: rowValid[{row}] is {rowValid[row]}, sibling gave {flags[row]}");
        }

        return null;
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
            {
                evaluate.Add(key + Outcome(expected.Error) + "\t-\t-\t-\t-");
            }
            else
            {
                var isSeries = expected.Value.IsValid && expected.Value.Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector;
                var bits = "-";
                if (isSeries)
                {
                    var rows = expected.Value.Type.Kind == MathBlockValueKind.Vector
                        ? expected.Value.AsVector().ToArray()
                        : [.. expected.Value.AsBooleanVector().ToArray().Select(static flag => flag ? 1f : 0f)];
                    bits = Sha(rows);
                }

                evaluate.Add(key + Line("ok", expected.Value.Type.Rows, expected.Value.IsValid, NonConvergedOf(operation, inputs), bits));
            }

            if (actual.Error is not null)
            {
                span.Add(key + Outcome(actual.Error) + "\t-\t-\t-\t-");
            }
            else
            {
                var count = Math.Min(actual.Result.Rows, actual.Buffer.Length);
                var bits = actual.Result.IsValid ? Sha(actual.Buffer.AsSpan(0, count)) : "-";
                span.Add(key + Line("ok", actual.Result.Rows, actual.Result.IsValid, actual.Result.NonConvergedCount, bits));
            }
        }

        public void AddRowValid(
            MathBlockOperation operation,
            string label,
            MathBlockValue[] inputs,
            (Exception? Error, MathBlockValue Value, MathBlockValue Valid) expected,
            (Exception? Error, MathBlockEvaluation Result, float[] Buffer, bool[] RowValid) actual)
        {
            var key = operation.Identity + "\t" + label + "\t";
            if (expected.Error is not null)
            {
                evaluate.Add(key + Outcome(expected.Error) + "\t-\t-\t-\t-");
            }
            else
            {
                var bits = expected.Value.IsValid
                    ? Sha(expected.Value.AsVector().ToArray()) + ":" + ShaFlags([.. expected.Valid.AsBooleanVector()])
                    : "-";
                evaluate.Add(key + Line("ok", expected.Value.Type.Rows, expected.Value.IsValid, NonConvergedOf(operation, inputs), bits));
            }

            if (actual.Error is not null)
            {
                span.Add(key + Outcome(actual.Error) + "\t-\t-\t-\t-");
            }
            else
            {
                var count = Math.Min(actual.Result.Rows, actual.Buffer.Length);
                var bits = actual.Result.IsValid
                    ? Sha(actual.Buffer.AsSpan(0, count)) + ":" + ShaFlags(actual.RowValid.AsSpan(0, count))
                    : "-";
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

        private static string ShaFlags(ReadOnlySpan<bool> flags)
        {
            var bytes = new byte[flags.Length];
            for (var index = 0; index < flags.Length; index++)
                bytes[index] = flags[index] ? (byte)1 : (byte)0;
            return Convert.ToHexStringLower(SHA256.HashData(bytes));
        }
    }
}
