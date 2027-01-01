using System.Collections;
using System.Globalization;
using System.Linq.Expressions;
using System.Reflection;
using System.Runtime.Loader;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// No operation is slower on CoreCLR than in the released version, beyond the spread of the measurement. The released
/// assembly is loaded beside the one built here, and every operation that both catalogs have is measured in both on the
/// same inputs: on its first regression case and, for an operation over rows or lists, on long series of several input
/// classes. An operation whose lists cannot be made long is named in the table.
/// Operations are matched by identifier, the newest version of each side; one that only one side has is named in the
/// table. Costs are processor time of the measuring thread, as for the window cost bar. The
/// two are measured in turns (released, built, built, released) and compared by their fastest runs; what is slower is
/// measured again, longer, and fails if it is slower again. An operation that is slower on purpose stands in a list with
/// its reason and the release it is due in. MATHBLOCKS_BAR_FILTER restricts a run as it does for the window cost bar.
/// </summary>
[Collection("CudaCard")]
public sealed partial class MathBlockReleasedCostTests(ITestOutputHelper output)
{
    private const string FilterVariable = "MATHBLOCKS_BAR_FILTER";

    private const double LeastSpread = 0.05;

    private const int Rounds = 7;

    private const int LongerRounds = 21;

    // One sample is as many calls as fill this time.
    private const long SampleNanoseconds = 2_000_000;

    // A long series is cut where one call would take longer: a wide window of some operations takes microseconds per row.
    // With it a case takes about 0.13 s (7 rounds of 4 samples, the calibration included), so that the about 5,300 long
    // cases and the short ones of all operations stay under 15 minutes on one thread.
    private const long CallNanoseconds = 4_000_000;

    private const int LeastRows = 16;

    private const string Mean = "window.vector.mean";

    private const int WindowRows = 20_000;

    private const int ElementRows = 100_000;

    private const int WarmRows = 64;

    // Operations whose methods are compiled together, so that the wait for the optimising compiler is shared.
    private const int Batch = 25;

    // Operation identifier to why it is slower than the released version, and the release it is due in.
    private static readonly Dictionary<string, (string Reason, string Release)> SlowerOnPurpose = new(StringComparer.Ordinal);

    private static readonly int[] WindowWidths = [12, 89, 2_016];

    // The case in which a median jumps across a whole group of equal values from row to row: a wide window on two levels.
    // It is measured on many rows: on few, sorting the first window takes nearly all the time and hides a slow step from row
    // to row.
    private const int JumpWidth = 16_385;

    private const string JumpClass = "two-levels";

    // The sources whose window forms, the masked ones included, are measured on that case.
    private static readonly string[] JumpSources =
    [
        "vector.median", "vector.quantile", "vector.rank", "statistics.interquartile-range",
        "statistics.median-absolute-deviation", "statistics.pseudomedian"
    ];

    private static readonly string[] Classes = ["noise", "zeros-ones", "price-walk"];

    // The last two make the median and the Theil-Sen slope slow.
    private static readonly string[] WindowClasses = [.. Classes, "two-levels", "time-growth"];

    private static readonly Lazy<Library> Released = new(() => new Library(new AssemblyLoadContext("released")
        .LoadFromAssemblyPath(Path.GetFullPath(Metadata("ReleasedMathBlocksAssembly")))));

    // Processor time per row of the released window mean, measured as the window cost bar measures its own.
    internal static double ReleasedMeanCost(int width, string label) =>
        MathBlockWindowCostBarTests.CostPerRow(MathBlockCatalog.Standard.Get(Mean), width, label,
            inputs => Released.Value.Prepare(Mean, inputs));

    /// <summary>Measures the processor time of every operation against the released version of it.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void NoOperationIsSlowerThanInTheReleasedVersion()
    {
        var version = Metadata("ReleasedMathBlocksVersion");
        var released = Released.Value;
        var current = new Library(typeof(MathBlockCatalog).Assembly);
        var filter = Environment.GetEnvironmentVariable(FilterVariable);
        var newest = Newest();
        var shared = newest
            .Where(operation => released.Has(operation.Identifier))
            .OrderBy(operation => operation.Identifier, StringComparer.Ordinal)
            .ToArray();
        var operations = MathBlockWindowCostBarTests.Restrict(shared, filter);
        Assert.NotEmpty(operations);
        var name = string.IsNullOrEmpty(filter) ? "all" : filter.Replace('/', '-').Replace(',', '-');
        var run = new Run(released, current, Path.Combine(AppContext.BaseDirectory, $"released-cost-{name}.tsv"));
        File.WriteAllText(run.Table, "operation\tcase\told_ns\tnew_ns\tratio" + Environment.NewLine);
        WriteSkipped(run.Table, newest, released.Identifiers, version);

        foreach (var batch in operations.Chunk(Batch))
        {
            var cases = batch.SelectMany(operation => Cases(operation, run.Table)).ToArray();
            run.WarmUp(cases);
            run.Measure(cases, Rounds, "first");
        }

        var suspects = run.Slower.ToArray();
        run.Slower.Clear();
        run.WarmUp([.. suspects.Select(suspect => suspect.Case)]);
        run.Measure([.. suspects.Select(suspect => suspect.Case)], LongerRounds, "second");
        if (operations.Any(operation => string.Equals(operation.Identifier, Mean, StringComparison.Ordinal)))
            WriteMeanCosts(run.Table);
        var took = $"released cost, part {name}: {operations.Length} operations against {version}; table {run.Table}";
        var slower = run.Slower.Select(found => (found.Case.Identifier, found.Ratio, found.Text)).ToArray();
        Report(SlowerOnPurpose, slower, operations, run.Failed, version, took);
    }

    // The newest version of every operation built here.
    private static MathBlockOperation[] Newest() => MathBlockCatalog.Standard.Operations
        .GroupBy(operation => operation.Identifier, StringComparer.Ordinal)
        .Select(group => group.MaxBy(operation => operation.Version)!)
        .ToArray();

    // Names in the table the operations that only one side has.
    private static void WriteSkipped(
        string table, MathBlockOperation[] newest, IEnumerable<string> releasedNames, string version)
    {
        var released = releasedNames.ToHashSet(StringComparer.Ordinal);
        var identifiers = newest.Select(operation => operation.Identifier).ToHashSet(StringComparer.Ordinal);
        File.AppendAllLines(table,
        [
            .. identifiers.Where(identifier => !released.Contains(identifier)).Order(StringComparer.Ordinal)
                .Select(identifier => $"{identifier}\tskipped: not in {version}"),
            .. released.Where(identifier => !identifiers.Contains(identifier)).Order(StringComparer.Ordinal)
                .Select(identifier => $"{identifier}\tskipped: only in {version}")
        ]);
    }

    // The released and the built side in turns (released, built, built, released): the fastest sample of each, and the
    // spread, which is the larger distance from the fastest to the second fastest of a side and at least LeastSpread.
    private static (double Old, double New, double Spread) Turns(int rounds, Func<double> released, Func<double> built)
    {
        var oldTimes = new double[2 * rounds];
        var builtTimes = new double[2 * rounds];
        for (var round = 0; round < rounds; round++)
        {
            oldTimes[2 * round] = released();
            builtTimes[2 * round] = built();
            builtTimes[(2 * round) + 1] = built();
            oldTimes[(2 * round) + 1] = released();
        }

        Array.Sort(oldTimes);
        Array.Sort(builtTimes);
        var spread = Math.Max(LeastSpread, Math.Max(
            (oldTimes[1] - oldTimes[0]) / oldTimes[0], (builtTimes[1] - builtTimes[0]) / builtTimes[0]));
        return (oldTimes[0], builtTimes[0], spread);
    }

    // A device fault or a refused input of one case is reported, and the other cases are still measured.
    private static void Guarded(string what, List<string> failed, Action action)
    {
        try
        {
            action();
        }
        catch (Exception exception) when (exception is ArgumentException or InvalidOperationException
            or NotSupportedException or ArithmeticException
            or IndexOutOfRangeException or TargetInvocationException)
        {
            var cause = exception.InnerException ?? exception;
            var line = $"{what}: {cause.GetType().Name}: {cause.Message}";
            if (!failed.Contains(line, StringComparer.Ordinal))
                failed.Add(line);
        }
    }

    private static string Metadata(string key) =>
        typeof(MathBlockReleasedCostTests).Assembly.GetCustomAttributes<AssemblyMetadataAttribute>()
            .Single(attribute => string.Equals(attribute.Key, key, StringComparison.Ordinal)).Value!;

    // The window mean per row at every width and input class of the window cost bar, released beside built.
    private static void WriteMeanCosts(string table)
    {
        var mean = MathBlockCatalog.Standard.Get(Mean);
        var lines = MathBlockWindowCostBarTests.Widths.SelectMany(at => at.Classes.Select(label =>
        {
            var old = ReleasedMeanCost(at.Width, label);
            var built = MathBlockWindowCostBarTests.CostPerRow(mean, at.Width, label,
                inputs => () => _ = mean.Evaluate(inputs));
            return string.Create(CultureInfo.InvariantCulture,
                $"{Mean}\tper row w={at.Width} {label}\t{old:F3}\t{built:F3}\t{built / old:F3}");
        }));
        File.AppendAllLines(table, lines.ToArray());
    }

    private void Report(
        Dictionary<string, (string Reason, string Release)> listed,
        (string Identifier, double Ratio, string Text)[] found,
        MathBlockOperation[] operations,
        List<string> failed,
        string version,
        string took)
    {
        var slower = found.Where(entry => !listed.ContainsKey(entry.Identifier))
            .OrderByDescending(entry => entry.Ratio)
            .Select(entry => entry.Text)
            .ToArray();
        var listedSlower = found.Select(entry => entry.Identifier).ToHashSet(StringComparer.Ordinal);
        var fastAgain = operations.Select(operation => operation.Identifier)
            .Where(identifier => listed.ContainsKey(identifier) && !listedSlower.Contains(identifier))
            .ToArray();
        var known = MathBlockCatalog.Standard.Operations.Select(operation => operation.Identifier).ToHashSet(StringComparer.Ordinal);
        var unknown = listed.Keys.Where(key => !known.Contains(key)).ToArray();
        var built = typeof(MathBlockCatalog).Assembly.GetName().Version!;
        var overdue = listed.Where(entry => Version.Parse(entry.Value.Release) <= built)
            .Select(entry => $"{entry.Key}: due in {entry.Value.Release} ({entry.Value.Reason})")
            .ToArray();
        output.WriteLine(took);
        Console.WriteLine(took);
        Assert.True(slower.Length + fastAgain.Length + unknown.Length + overdue.Length + failed.Count == 0,
            string.Join(Environment.NewLine,
            [
                $"Slower than in {version} and not listed ({slower.Length}):", .. slower,
                $"Listed and no longer slower, to be taken off the list ({fastAgain.Length}):", .. fastAgain,
                $"Listed and naming no operation ({unknown.Length}):", .. unknown,
                $"Listed for the version being built ({built}) or an earlier one ({overdue.Length}):", .. overdue,
                $"Not measured ({failed.Count}):", .. failed
            ]));
    }

    private static bool Jumps(string identifier) =>
        JumpSources.Contains(identifier[(identifier.IndexOf('.', StringComparison.Ordinal) + 1)..], StringComparer.Ordinal);

    // Whether the operation computes these inputs; one that refuses their length or their values does not.
    private static bool Fits(MathBlockOperation operation, Func<int, MathBlockValue[]> inputs, int rows)
    {
        var fits = false;
        Guarded(operation.Identifier, [], () => fits = operation.Evaluate(inputs(rows)).IsValid);
        return fits;
    }

    // The first regression case, and for an operation over rows or lists the long series.
    private static IEnumerable<Case> Cases(MathBlockOperation operation, string table)
    {
        var identifier = operation.Identifier;
        yield return new Case(operation, "short", _ => [.. operation.RegressionCases[0].Inputs], 0, Warm: true);
        if (identifier.StartsWith("window", StringComparison.Ordinal))
        {
            foreach (var width in WindowWidths)
            {
                foreach (var label in WindowClasses)
                    yield return new Case(operation, $"w={width} {label}",
                        rows => MathBlockWindowCostBarTests.Inputs(operation, width, rows + width - 1, label),
                        WindowRows, Warm: width == WindowWidths[0]);
            }

            if (Jumps(identifier))
            {
                yield return new Case(operation, $"w={JumpWidth} {JumpClass}",
                    rows => MathBlockWindowCostBarTests.Inputs(operation, JumpWidth, rows + JumpWidth - 1, JumpClass),
                    WindowRows, Warm: false);
            }
        }
        else if (operation.RegressionCases[0].Inputs.Any(value => Length(value) > 0))
        {
            // The first filling that the operation computes: some refuse a plain series, and some any list but their own.
            Filling[] fillings = MathBlockWindowCostBarTests.TakesDistributions(operation)
                ? [Filling.Distribution, Filling.FirstCase]
                : [Filling.Series, Filling.Distribution, Filling.FirstCase];
            var fitted = false;
            var repeated = false;
            foreach (var label in Classes)
            {
                foreach (var filling in fillings)
                {
                    Func<int, MathBlockValue[]> inputs = rows => RowInputs(operation, rows, label, filling);
                    if (!Fits(operation, inputs, WarmRows))
                        continue;
                    fitted = true;
                    // The first case's list is the same for every input class, so it is measured once.
                    if (filling != Filling.FirstCase || !repeated)
                    {
                        var name = filling == Filling.Series ? label : $"{label} {filling}";
                        yield return new Case(operation, name, inputs, ElementRows, Warm: true);
                    }

                    repeated |= filling == Filling.FirstCase;
                    break;
                }
            }

            if (!fitted)
                File.AppendAllLines(table, [$"{identifier}\tskipped: computes no list of {WarmRows} rows"]);
        }
    }

    private static int Length(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Vector => value.AsVector().Count,
        MathBlockValueKind.BooleanVector => value.AsBooleanVector().Count,
        MathBlockValueKind.ComplexVector => value.AsComplexVector().Count,
        _ => 0
    };

    // The list of the regression case, again and again.
    private static MathBlockValue Repeated(MathBlockValue value, int rows)
    {
        var cells = Enumerable.Range(0, rows).Select(row => row % Length(value));
        return value.Type.Kind switch
        {
            MathBlockValueKind.Vector => MathBlockValue.Vector(
                cells.Select(cell => value.AsVector()[cell]), value.Type.Unit),
            MathBlockValueKind.BooleanVector => MathBlockValue.BooleanVector(
                cells.Select(cell => value.AsBooleanVector()[cell]).ToArray()),
            _ => MathBlockValue.ComplexVector(cells.Select(cell => value.AsComplexVector()[cell]), value.Type.Unit)
        };
    }

    // The regression case with every series as long as the first one made long. The other inputs stay, a convolution's
    // short kernel among them; in plain series, indices and contiguity counts become the row numbers.
    private static MathBlockValue[] RowInputs(MathBlockOperation operation, int rows, string label, Filling filling)
    {
        var result = operation.RegressionCases[0].Inputs.ToArray();
        var first = Array.FindIndex(result, value => Length(value) > 0);
        var length = Length(result[first]);
        var random = new Random(20_261_223);
        for (var index = first; index < result.Length; index++)
        {
            var value = result[index];
            var count = Length(value);
            if (filling == Filling.Series && index > first && value.Type.Kind == MathBlockValueKind.Vector &&
                (string.Equals(operation.Identifier, "vector.gather", StringComparison.Ordinal) ||
                 value.AsVector().SequenceEqual(Enumerable.Range(0, count).Select(row => (float)row))))
            {
                result[index] = MathBlockValue.Vector(Enumerable.Range(0, rows).Select(row => (float)row), value.Type.Unit);
            }
            else if (count == length &&
                     (index == first || !string.Equals(operation.Identifier, "sequence.convolution", StringComparison.Ordinal)))
            {
                result[index] = value.Type.Kind switch
                {
                    _ when filling == Filling.FirstCase => Repeated(value, rows),
                    MathBlockValueKind.Vector when filling == Filling.Distribution => MathBlockValue.Vector(
                        MathBlockWindowCostBarTests.Distribution(label, rows, rows, false, random), value.Type.Unit),
                    MathBlockValueKind.Vector => MathBlockValue.Vector(
                        MathBlockWindowCostBarTests.Series(label, rows, random), value.Type.Unit),
                    MathBlockValueKind.BooleanVector => MathBlockValue.BooleanVector(
                        Enumerable.Range(0, rows).Select(_ => random.Next(3) != 0).ToArray()),
                    _ => MathBlockValue.ComplexVector(
                        MathBlockWindowCostBarTests.Series(label, rows, random)
                            .Zip(MathBlockWindowCostBarTests.Series(label, rows, random),
                                (real, imaginary) => new MathBlockComplexValue(real, imaginary)),
                        value.Type.Unit)
                };
            }
        }

        return result;
    }

    // What the long lists hold: plain series of the input class, lists that add up to 1, or the regression case's list
    // repeated.
    private enum Filling
    {
        Series,
        Distribution,
        FirstCase
    }

    // Rows is 0 for the regression case; Warm says whether the case's methods are compiled before it is measured.
    private sealed record Case(
        MathBlockOperation Operation, string Name, Func<int, MathBlockValue[]> Inputs, int Rows, bool Warm)
    {
        internal string Identifier => Operation.Identifier;
    }

    private sealed class Run(Library released, Library current, string table)
    {
        internal string Table { get; } = table;

        internal List<(Case Case, double Ratio, string Text)> Slower { get; } = [];

        internal List<string> Failed { get; } = [];

        // The runtime compiles a method with optimisation once it was called 30 times and no new method was compiled
        // for 100 ms. The second round is for the methods that only the optimised code of the first calls.
        internal void WarmUp(Case[] cases)
        {
            const int Calls = 40;
            const int CompilationMilliseconds = 250;
            for (var round = 0; round < 2; round++)
            {
                foreach (var item in cases.Where(item => item.Warm))
                {
                    Guarded($"{item.Identifier} {item.Name}", Failed, () =>
                    {
                        var inputs = item.Inputs(item.Rows == 0 ? 0 : WarmRows);
                        _ = Time(released.Prepare(item.Identifier, inputs), Calls);
                        _ = Time(current.Prepare(item.Identifier, inputs), Calls);
                    });
                }

                Thread.Sleep(CompilationMilliseconds);
            }
        }

        internal void Measure(Case[] cases, int rounds, string pass)
        {
            var lines = new List<string>();
            foreach (var item in cases)
                Guarded($"{item.Identifier} {item.Name}", Failed, () => lines.Add(Compare(item, rounds, pass)));
            // Written batch by batch, so that a run that is stopped keeps what it measured.
            File.AppendAllLines(Table, lines);
        }

        private string Compare(Case item, int rounds, string pass)
        {
            var rows = Rows(item);
            var inputs = item.Inputs(rows);
            var old = released.Prepare(item.Identifier, inputs);
            var built = current.Prepare(item.Identifier, inputs);
            // An invalid result may be found early, so its time says little: the table marks it.
            var result = item.Operation.Evaluate(inputs).IsValid ? string.Empty : "\tinvalid result";
            _ = Time(old, 1);
            _ = Time(built, 1);
            var calls = 1;
            while (Time(old, calls) < SampleNanoseconds)
                calls *= 2;
            var (oldTime, builtTime, spread) = Turns(
                rounds, () => (double)Time(old, calls) / calls, () => (double)Time(built, calls) / calls);
            var ratio = builtTime / oldTime;
            var shown = item.Rows == 0 ? item.Name : $"{item.Name} rows={rows.ToString(CultureInfo.InvariantCulture)}";
            var line = string.Create(CultureInfo.InvariantCulture,
                $"{item.Identifier}\t{shown} ({pass})\t{oldTime:F1}\t{builtTime:F1}\t{ratio:F3}{result}");
            if (builtTime > oldTime * (1.0 + spread))
                Slower.Add((item, ratio, string.Create(CultureInfo.InvariantCulture,
                    $"{item.Identifier} {shown}: {oldTime:F1} to {builtTime:F1} ns a call, {ratio:F2} times, spread {spread:P0}")));
            return line;
        }

        // The rows of a long series: the full number, or fewer where a call of either version would take too long.
        private int Rows(Case item)
        {
            if (item.Rows == 0)
                return 0;
            var rows = LeastRows;
            while (true)
            {
                var inputs = item.Inputs(rows);
                var time = Math.Max(
                    Time(released.Prepare(item.Identifier, inputs), 1),
                    Time(current.Prepare(item.Identifier, inputs), 1));
                if (rows == item.Rows || time >= CallNanoseconds / 2)
                    return rows;
                var next = (int)Math.Min(item.Rows, rows * Math.Clamp(CallNanoseconds / Math.Max(1L, time), 2L, 16L));
                // A list that is refused at this length, as one that is no power of two or above a size limit, is tried
                // at the powers of two below it.
                if (item.Rows == ElementRows && !Fits(item.Operation, item.Inputs, next))
                {
                    next = (int)System.Numerics.BitOperations.RoundDownToPowerOf2((uint)next);
                    while (next > rows && !Fits(item.Operation, item.Inputs, next))
                        next /= 2;
                    if (next <= rows)
                        return rows;
                }

                rows = next;
            }
        }

        private static long Time(Action call, int calls)
        {
            var started = MathBlockWindowCostBarTests.ThreadNanoseconds();
            for (var index = 0; index < calls; index++)
                call();
            return MathBlockWindowCostBarTests.ThreadNanoseconds() - started;
        }
    }

    // One version of the library, reached by reflection: the types of the two versions are different types with the same
    // names. Both versions go through this class, so that a measured call costs the same on both sides.
    private sealed partial class Library
    {
        private readonly Assembly assembly;

        private readonly Dictionary<string, object> operations;

        private readonly object registry;

        internal Library(Assembly assembly)
        {
            this.assembly = assembly;
            registry = Find("MathBlockCatalog").GetProperty("Standard")!.GetValue(null)!;
            operations = ((IEnumerable)Property(registry, "Operations")).Cast<object>()
                .GroupBy(operation => (string)Property(operation, "Identifier"), StringComparer.Ordinal)
                .ToDictionary(
                    group => group.Key,
                    group => group.MaxBy(operation => (int)Property(operation, "Version"))!,
                    StringComparer.Ordinal);
        }

        internal IEnumerable<string> Identifiers => operations.Keys;

        internal bool Has(string identifier) => operations.ContainsKey(identifier);

        private static object Property(object source, string name) =>
            source.GetType().GetProperty(name)!.GetValue(source)!;

        // One call of the newest version of the operation on these inputs, as one delegate.
        internal Action Prepare(string identifier, MathBlockValue[] inputs)
        {
            var made = Array.CreateInstance(Find("MathBlockValue"), inputs.Length);
            for (var index = 0; index < inputs.Length; index++)
                made.SetValue(Make(inputs[index]), index);
            var operation = operations[identifier];
            var evaluate = operation.GetType().GetMethod("Evaluate", [made.GetType()])!;
            return Expression.Lambda<Action>(
                Expression.Call(Expression.Constant(operation), evaluate, Expression.Constant(made))).Compile();
        }

        // The same value as a value of this version.
        private object Make(MathBlockValue source)
        {
            var unit = Create("MathBlockUnit",
                Rational(source.Type.Unit.Dimension0), Rational(source.Type.Unit.Dimension1),
                Rational(source.Type.Unit.Dimension2), Rational(source.Type.Unit.Dimension3));
            return source.Type.Kind switch
            {
                MathBlockValueKind.Scalar => Value("Scalar", source.AsScalar(), unit),
                MathBlockValueKind.Boolean => Value("Boolean", source.AsBoolean()),
                MathBlockValueKind.Complex => Value("Complex", ComplexNumber(source.AsComplex()), unit),
                MathBlockValueKind.Vector => Value("Vector", source.AsVector().ToArray(), unit),
                MathBlockValueKind.BooleanVector => Value("BooleanVector", source.AsBooleanVector().ToArray()),
                MathBlockValueKind.ComplexVector => Value("ComplexVector",
                    Items("MathBlockComplexValue", source.AsComplexVector(), ComplexNumber), unit),
                MathBlockValueKind.Matrix => Value("Matrix", Create("MathBlockMatrix",
                    source.AsMatrix().Rows, source.AsMatrix().Columns, source.AsMatrix().ToArray()), unit),
                MathBlockValueKind.ComplexMatrix => Value("ComplexMatrix", Create("MathBlockComplexMatrix",
                    source.AsComplexMatrix().Rows, source.AsComplexMatrix().Columns,
                    Items("MathBlockComplexValue", source.AsComplexMatrix().ToArray(), ComplexNumber)), unit),
                MathBlockValueKind.PointSet => Value("PointSet", Create("MathBlockPointSet",
                    Items("MathBlockPoint", source.AsPointSet(), point => Create("MathBlockPoint", point.X, point.Y))), unit),
                MathBlockValueKind.Graph => Value("Graph", Create("MathBlockGraph", source.AsGraph().VertexCount,
                    Items("MathBlockGraphEdge", source.AsGraph(),
                        edge => Create("MathBlockGraphEdge", edge.From, edge.To, edge.Weight))), unit),
                MathBlockValueKind.RunSet => Value("RunSet", Create("MathBlockRunSet",
                    Items("MathBlockRun", source.AsRunSet(),
                        run => Create("MathBlockRun", run.Start, run.Length, run.Value))), unit),
                _ => throw new NotSupportedException($"A value of kind {source.Type.Kind} is not carried over.")
            };
        }

        private Type Find(string name) => assembly.GetType($"Supprocom.MathBlocks.{name}", throwOnError: true)!;

        private object Create(string name, params object[] arguments) => Activator.CreateInstance(Find(name), arguments)!;

        private object Value(string factory, params object[] arguments) => Find("MathBlockValue")
            .GetMethods(BindingFlags.Public | BindingFlags.Static)
            .Single(method => string.Equals(method.Name, factory, StringComparison.Ordinal) &&
                              method.GetParameters().Length == arguments.Length)
            .Invoke(null, arguments)!;

        private object Rational(MathRational value) => Create("MathRational", value.Numerator, value.Denominator);

        private object ComplexNumber(MathBlockComplexValue value) =>
            Create("MathBlockComplexValue", value.Real, value.Imaginary);

        private Array Items<T>(string name, IEnumerable<T> items, Func<T, object> make)
        {
            var source = items.ToArray();
            var result = Array.CreateInstance(Find(name), source.Length);
            for (var index = 0; index < source.Length; index++)
                result.SetValue(make(source[index]), index);
            return result;
        }
    }
}
