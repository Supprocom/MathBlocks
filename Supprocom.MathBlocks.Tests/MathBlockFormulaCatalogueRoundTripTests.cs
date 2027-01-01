using System.Globalization;
using System.Text;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Takes every operation of the standard catalog, alone and nested, out to both formats and back. The operations, their argument types and
/// their values come from the catalog; numbers (lags, window widths, thresholds) are written into the formula.
/// </summary>
public sealed class MathBlockFormulaCatalogueRoundTripTests(ITestOutputHelper output)
{
    private static readonly MathBlockFormulaFormat[] Formats = [MathBlockFormulaFormat.ContentMathMl, MathBlockFormulaFormat.OpenMath];

    private static readonly MathBlocksCoreCLRWorker SequentialWorker = new(maximumConcurrency: 1);

    private const int Levels = 3;

    // The nestings that the type rules refuse in the nested test.
    private const int RefusedNestings = 0;

    // One formula: a variable, a written number or an operation on formulas.
    private sealed record Term(MathBlockOperation? Operation, Term[] Arguments, MathBlockValue Value);

    private static Term Leaf(MathBlockValue value) => new(null, [], value);

    private static Term Call(MathBlockOperation operation) =>
        new(operation, operation.PerformanceCase.Inputs.ToArray().Select(Leaf).ToArray(), default);

    // The type a program gives the term: that of its operation for the types of its arguments, whose shape can be open where a value's is fixed.
    private static MathBlockType DeclaredType(Term term) => term.Operation is { } operation
        ? operation.ResolveOutputType([.. term.Arguments.Select(DeclaredType)])
        : term.Value.Type;

    // An operation can refuse an argument whose shape is open, such as a determinant of a matrix of unknown size.
    private static bool Accepts(MathBlockOperation operation, Term[] arguments)
    {
        try
        {
            _ = operation.ResolveOutputType([.. arguments.Select(DeclaredType)]);
            return true;
        }
        catch (Exception exception) when (exception is ArgumentException or InvalidOperationException or OverflowException)
        {
            return false;
        }
    }

    private sealed class Written(MathBlockFormulaFormat format)
    {
        private readonly MathBlockProgramBuilder builder = new(MathBlockCatalog.Standard);
        public StringBuilder Text { get; } = new();
        public Dictionary<string, MathBlockType> Types { get; } = new(StringComparer.Ordinal);
        public Dictionary<string, MathBlockValue> Values { get; } = new(StringComparer.Ordinal);

        public int Add(Term term)
        {
            var openMath = format == MathBlockFormulaFormat.OpenMath;
            if (term.Operation is { } operation)
            {
                Text.Append(openMath
                    ? $"<OMA><OMS name=\"{operation.Identifier}@{operation.Version}\"/>"
                    : $"<apply><csymbol>{operation.Identifier}@{operation.Version}</csymbol>");
                var inputs = term.Arguments.Select(Add).ToArray();
                Text.Append(openMath ? "</OMA>" : "</apply>");
                return builder.Apply(operation.Identifier, operation.Version, inputs);
            }
            // A plain number is written in the formula; everything else is a variable.
            if (term.Value.Type.Kind == MathBlockValueKind.Scalar && term.Value.Type.Unit == default && term.Value.IsValid)
            {
                var number = term.Value.AsScalar().ToString("R", CultureInfo.InvariantCulture);
                Text.Append(openMath ? $"<OMF dec=\"{number}\"/>" : $"<cn>{number}</cn>");
                return builder.Constant(term.Value);
            }
            var name = $"v{Values.Count}";
            Values.Add(name, term.Value);
            Types.Add(name, term.Value.Type);
            Text.Append(openMath ? $"<OMV name=\"{name}\"/>" : $"<ci>{name}</ci>");
            return builder.Input(name, term.Value.Type);
        }

        public MathBlockProgram Build(int root) => builder.Output("result", root).Build();
    }

    // Value bits and validity of a result, or the exception evaluation throws.
    private static string Outcome(MathBlockProgram program, Dictionary<string, MathBlockValue> values)
    {
        try
        {
            var result = program.Evaluate(values)["result"];
            return result.IsValid
                ? MathBlockOpenMathValueText(result)
                : "invalid: " + result.InvalidReason;
        }
        catch (AggregateException exception) when (AreExpectedEvaluationExceptions(exception))
        {
            return SequentialFailureOutcome(program, values, exception);
        }
        catch (Exception exception) when (IsExpectedEvaluationException(exception))
        {
            return FormatEvaluationException(exception);
        }
    }

    private static bool IsExpectedEvaluationException(Exception exception) =>
        exception is ArgumentException or InvalidOperationException or OverflowException or NotSupportedException;

    private static bool AreExpectedEvaluationExceptions(AggregateException exception)
    {
        var inner = exception.Flatten().InnerExceptions;
        if (inner.Count == 0)
            return false;
        foreach (var item in inner)
        {
            if (!IsExpectedEvaluationException(item))
                return false;
        }
        return true;
    }

    private static string FormatEvaluationException(Exception exception) =>
        exception.GetType().Name + ": " + exception.Message;

    private static string SequentialFailureOutcome(
        MathBlockProgram program,
        Dictionary<string, MathBlockValue> values,
        AggregateException parallelException)
    {
        try
        {
            _ = SequentialWorker.Execute(program, values);
        }
        catch (Exception exception) when (IsExpectedEvaluationException(exception))
        {
            return FormatEvaluationException(exception);
        }

        var inner = parallelException.Flatten().InnerExceptions;
        return string.Join(
            "; ",
            inner.Select(FormatEvaluationException).Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal));
    }

    // The canonical export of a constant holds every bit of a value of any kind.
    private static string MathBlockOpenMathValueText(MathBlockValue value)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        return MathBlockOpenMath.Export(builder.Output("value", builder.Constant(value)).Build());
    }

    private static string? Check(Term term, string label)
    {
        foreach (var format in Formats)
        {
            try
            {
                var written = new Written(format);
                var root = written.Add(term);
                var program = written.Build(root);
                var expected = Outcome(program, written.Values);
                var fromText = MathBlockFormulaInterchange.Import(written.Text.ToString(), format, written.Types, "result").Program;
                if (!string.Equals(program.Fingerprint, fromText.Fingerprint, StringComparison.Ordinal))
                    return $"{label}/{format}: the written formula imports to another program";
                foreach (var exportFormat in Formats)
                {
                    var exported = MathBlockFormulaInterchange.Export(program, "result", exportFormat);
                    var again = MathBlockFormulaInterchange.Import(exported, exportFormat).Program;
                    if (!string.Equals(program.Fingerprint, again.Fingerprint, StringComparison.Ordinal))
                        return $"{label}/{exportFormat}: the export imports to another program";
                    if (!string.Equals(expected, Outcome(again, written.Values), StringComparison.Ordinal))
                        return $"{label}/{exportFormat}: the export imports with other bits";
                    var exported3 = MathBlockFormulaInterchange.Export(program, "result", exportFormat, MathBlockFormulaInterchange.Profile3);
                    var again3 = MathBlockFormulaInterchange.Import(exported3, exportFormat).Program;
                    if (!string.Equals(program.Fingerprint, again3.Fingerprint, StringComparison.Ordinal))
                        return $"{label}/{exportFormat}/profile3: the export imports to another program";
                    if (!string.Equals(expected, Outcome(again3, written.Values), StringComparison.Ordinal))
                        return $"{label}/{exportFormat}/profile3: the export imports with other bits";
                }
            }
            catch (Exception exception) when (exception is ArgumentException or InvalidOperationException or FormatException or NotSupportedException)
            {
                return $"{label}/{format}: {exception.GetType().Name}: {exception.Message}";
            }
        }
        return null;
    }

    private static void Report(List<string> failures) =>
        Assert.True(failures.Count == 0, $"{failures.Count} failures{Environment.NewLine}{string.Join(Environment.NewLine, failures.Take(40))}");

    /// <summary>Verifies every operation alone.</summary>
    [Fact]
    public void EveryOperationGoesOutAndComesBack()
    {
        var failures = new List<string>();
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            if (Check(Call(operation), operation.Identity) is { } failure)
                failures.Add(failure);
        }
        Report(failures);
    }

    /// <summary>
    /// Verifies every operation with operations as its arguments: each argument is replaced by the first other operation of the catalog whose
    /// result has the argument's type, a few levels deep.
    /// </summary>
    [Fact]
    public void EveryOperationGoesOutAndComesBackNested()
    {
        var producers = new Dictionary<MathBlockType, List<MathBlockOperation>>();
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            MathBlockValue result;
            try
            {
                result = operation.Evaluate(operation.PerformanceCase.Inputs.ToArray());
            }
            catch (Exception exception) when (exception is ArgumentException or InvalidOperationException or NotSupportedException)
            {
                continue;
            }
            if (!result.IsValid)
                continue;
            if (!producers.TryGetValue(result.Type, out var list))
                producers.Add(result.Type, list = []);
            list.Add(operation);
        }

        var failures = new List<string>();
        var nested = 0;
        var refused = new List<string>();
        var turn = 0;
        Term Deepen(Term term, int level)
        {
            if (level == 0)
                return term;
            var arguments = (Term[])term.Arguments.Clone();
            for (var index = 0; index < arguments.Length; index++)
            {
                if (!producers.TryGetValue(arguments[index].Value.Type, out var list))
                    continue;
                // The producers are taken in turn, so that many operations appear inside others.
                var leaf = arguments[index];
                arguments[index] = Deepen(Call(list[turn++ % list.Count]), level - 1);
                if (Accepts(term.Operation!, arguments))
                {
                    nested++;
                }
                else
                {
                    refused.Add($"{term.Operation!.Identity} argument {index}: {arguments[index].Operation!.Identity}");
                    arguments[index] = leaf;
                }
            }
            return term with { Arguments = arguments };
        }

        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            if (Check(Deepen(Call(operation), Levels), operation.Identity) is { } failure)
                failures.Add(failure);
        }
        var refusals = $"{refused.Count} refused nestings{Environment.NewLine}{string.Join(Environment.NewLine, refused)}";
        output.WriteLine(refusals);
        Assert.True(nested > MathBlockCatalog.Standard.Operations.Count, $"only {nested} nested operations");
        Report(failures);
        Assert.True(refused.Count == RefusedNestings, refusals);
    }
}
