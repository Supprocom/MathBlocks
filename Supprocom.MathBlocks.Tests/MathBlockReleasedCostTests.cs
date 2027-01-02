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
/// classes. An operation whose lists cannot be made long is named in the table. Programs of vector, Boolean vector and
/// elementwise operations, of one operation and of a chain of them, are measured the same way, with one thread.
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

    // Operation identifier or program name to why it is slower than the released version, and the release it is due in.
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

    // For each family a chain of operations that both versions have. A step reads the result of the step before it, the
    // first step input 0, and then the inputs at Others. The inputs are two series and a number, which is also the fill of
    // the elementwise forms; for the Boolean vectors they are two lists of flags.
    private static readonly (string Family, Step[] Chain)[] Families =
    [
        ("vector",
        [
            new("vector.add", 1), new("vector.multiply", 1), new("vector.scale", 2), new("vector.add-scalar", 2),
            new("vector.subtract", 0), new("vector.absolute"), new("vector.square-root"), new("vector.add", 1)
        ]),
        ("boolean-vector",
        [
            new("boolean-vector.and", 1), new("boolean-vector.or", 1), new("boolean-vector.xor", 1),
            new("boolean-vector.not"), new("boolean-vector.and", 0), new("boolean-vector.or", 1),
            new("boolean-vector.xor", 0), new("boolean-vector.not")
        ]),
        ("elementwise",
        [
            new("elementwise.scalar.add", 1, 2), new("elementwise.scalar.multiply", 1, 2),
            new("elementwise.scalar.subtract", 0, 2), new("elementwise.scalar.absolute", 2),
            new("elementwise.scalar.square-root", 2), new("elementwise.scalar.add", 1, 2),
            new("elementwise.scalar.multiply", 1, 2), new("elementwise.scalar.subtract", 0, 2)
        ])
    ];

    // The programs measured: of each family one operation and the whole chain.
    private static readonly (string Name, string Family, Step[] Steps)[] Programs =
    [
        .. Families.SelectMany(at => new[]
        {
            ($"program.{at.Family}.one", at.Family, at.Chain[..1]),
            ($"program.{at.Family}.chain", at.Family, at.Chain)
        })
    ];

    private static readonly int[] ProgramRows = [10, 100, 1_000, 100_000];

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
        var operations = MathBlockWindowCostBarTests.Restrict(shared, operation => operation.Identifier, filter);
        var programs = MathBlockWindowCostBarTests.Restrict(Programs, program => program.Name, filter);
        Assert.True(operations.Length + programs.Length > 0, "The filter names nothing to measure.");
        var name = string.IsNullOrEmpty(filter) ? "all" : filter.Replace('/', '-').Replace(',', '-');
        var run = new Run(released, current, Path.Combine(AppContext.BaseDirectory, $"released-cost-{name}.tsv"));
        File.WriteAllText(run.Table, "operation\tcase\told_ns\tnew_ns\tratio" + Environment.NewLine);
        WriteSkipped(run.Table, newest, released.Identifiers, version);

        var batches = operations.Chunk(Batch)
            .Select(batch => batch.SelectMany(operation => Cases(operation, run.Table)).ToArray())
            .Append([.. programs.SelectMany(ProgramCases)]);
        foreach (var cases in batches)
        {
            run.WarmUp(cases);
            run.Measure(cases, Rounds, "first");
        }

        var suspects = run.Slower.ToArray();
        run.Slower.Clear();
        run.WarmUp([.. suspects.Select(suspect => suspect.Case)]);
        run.Measure([.. suspects.Select(suspect => suspect.Case)], LongerRounds, "second");
        if (operations.Any(operation => string.Equals(operation.Identifier, Mean, StringComparison.Ordinal)))
            WriteMeanCosts(run.Table);
        var took = $"released cost, part {name}: {operations.Length} operations and {programs.Length} programs against " +
            $"{version}; table {run.Table}";
        var slower = run.Slower.Select(found => (found.Case.Identifier, found.Ratio, found.Text)).ToArray();
        string[] measured = [.. operations.Select(operation => operation.Identifier), .. programs.Select(program => program.Name)];
        Report(SlowerOnPurpose, slower, measured, run.Failed, version, took);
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
        string[] measured,
        List<string> failed,
        string version,
        string took)
    {
        var slower = found.Where(entry => !listed.ContainsKey(entry.Identifier))
            .OrderByDescending(entry => entry.Ratio)
            .Select(entry => entry.Text)
            .ToArray();
        var listedSlower = found.Select(entry => entry.Identifier).ToHashSet(StringComparer.Ordinal);
        var fastAgain = measured
            .Where(identifier => listed.ContainsKey(identifier) && !listedSlower.Contains(identifier))
            .ToArray();
        var known = MathBlockCatalog.Standard.Operations.Select(operation => operation.Identifier)
            .Concat(Programs.Select(program => program.Name)).ToHashSet(StringComparer.Ordinal);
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
                $"Listed and naming no operation or program ({unknown.Length}):", .. unknown,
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
        yield return new Case(identifier, operation, [], "short", _ => [.. operation.RegressionCases[0].Inputs], 0, Warm: true);
        if (identifier.StartsWith("window", StringComparison.Ordinal))
        {
            foreach (var width in WindowWidths)
            {
                foreach (var label in WindowClasses)
                    yield return new Case(identifier, operation, [], $"w={width} {label}",
                        rows => MathBlockWindowCostBarTests.Inputs(operation, width, rows + width - 1, label),
                        WindowRows, Warm: width == WindowWidths[0]);
            }

            if (Jumps(identifier))
            {
                yield return new Case(identifier, operation, [], $"w={JumpWidth} {JumpClass}",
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
                        yield return new Case(identifier, operation, [], name, inputs, ElementRows, Warm: true);
                    }

                    repeated |= filling == Filling.FirstCase;
                    break;
                }
            }

            if (!fitted)
                File.AppendAllLines(table, [$"{identifier}\tskipped: computes no list of {WarmRows} rows"]);
        }
    }

    // A program over each number of rows.
    private static IEnumerable<Case> ProgramCases((string Name, string Family, Step[] Steps) program) =>
        ProgramRows.Select(count => new Case(program.Name, null, program.Steps, "noise",
            rows => ProgramInputs(program.Family, rows), count, Warm: true));

    private static MathBlockValue[] ProgramInputs(string family, int rows)
    {
        var random = new Random(20_270_101);
        MathBlockValue Flags() => MathBlockValue.BooleanVector(
            Enumerable.Range(0, rows).Select(_ => random.Next(3) != 0).ToArray());
        MathBlockValue Series() => MathBlockValue.Vector(
            MathBlockWindowCostBarTests.Series("noise", rows, random));
        return string.Equals(family, "boolean-vector", StringComparison.Ordinal)
            ? [Flags(), Flags()]
            : [Series(), Series(), MathBlockValue.Scalar(0.5f)];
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

    // One operation of a program: the identifier and, after the result of the step before it, the inputs that it reads.
    private sealed record Step(string Identifier, params int[] Others);

    // An operation, or with none the program of the steps. Rows is 0 for the regression case; Warm says whether the case's
    // methods are compiled before it is measured.
    private sealed record Case(
        string Identifier, MathBlockOperation? Operation, Step[] Steps, string Name, Func<int, MathBlockValue[]> Inputs,
        int Rows, bool Warm);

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
                        _ = Time(Prepare(released, item, inputs), Calls);
                        _ = Time(Prepare(current, item, inputs), Calls);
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
            var old = Prepare(released, item, inputs);
            var built = Prepare(current, item, inputs);
            // An invalid result may be found early, so its time says little: the table marks it.
            var result = IsValid(item, inputs) ? string.Empty : "\tinvalid result";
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

        // One call of the case in one version.
        private static Action Prepare(Library library, Case item, MathBlockValue[] inputs)
        {
            if (item.Operation is not null)
                return library.Prepare(item.Identifier, inputs);
            var program = library.Program(item.Steps, inputs);
            return () => _ = program();
        }

        // Whether the case's result is valid. A program's result is also the same in both versions, bit for bit.
        private bool IsValid(Case item, MathBlockValue[] inputs)
        {
            if (item.Operation is { } operation)
                return operation.Evaluate(inputs).IsValid;
            var bits = current.Bits(item.Steps, inputs);
            if (!released.Bits(item.Steps, inputs).SequenceEqual(bits))
                throw new InvalidOperationException("The two versions give different bits.");
            return bits.Length > 0;
        }

        // The rows of a long series: the full number, or fewer where a call of either version would take too long. They are
        // enough that a call takes twice the time of the least rows, so that what comes before the first row, as sorting a
        // wide window, is at most half of it. A program has the rows that it is listed with.
        private int Rows(Case item)
        {
            if (item.Rows == 0 || item.Operation is not { } operation)
                return item.Rows;
            var rows = LeastRows;
            var least = long.MaxValue;
            while (true)
            {
                var inputs = item.Inputs(rows);
                var time = Math.Max(
                    Time(released.Prepare(item.Identifier, inputs), 1),
                    Time(current.Prepare(item.Identifier, inputs), 1));
                least = Math.Min(least, time);
                if (rows == item.Rows || (time >= CallNanoseconds / 2 && time >= 2 * least))
                    return rows;
                var next = (int)Math.Min(item.Rows, rows * Math.Clamp(CallNanoseconds / Math.Max(1L, time), 2L, 16L));
                // A list that is refused at this length, as one that is no power of two or above a size limit, is tried
                // at the powers of two below it.
                if (item.Rows == ElementRows && !Fits(operation, item.Inputs, next))
                {
                    next = 1 << System.Numerics.BitOperations.Log2((uint)next);
                    while (next > rows && !Fits(operation, item.Inputs, next))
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
            var listType = typeof(IReadOnlyList<>).MakeGenericType(Find("MathBlockValue"));
            var evaluate = operation.GetType().GetMethod("Evaluate", [listType])!;
            return Expression.Lambda<Action>(
                Expression.Call(Expression.Constant(operation), evaluate, Expression.Constant(made, listType))).Compile();
        }

        // One run of a program of the newest versions, built here, on one thread, so that the thread's clock sees all of it.
        internal Func<object> Program(Step[] steps, MathBlockValue[] inputs)
        {
            var (builder, named, nodes) = Begin(inputs);
            var result = nodes[0];
            foreach (var step in steps)
            {
                int[] arguments = [result, .. step.Others.Select(other => nodes[other])];
                result = (int)Call(
                    builder, "Apply", step.Identifier, (int)Property(operations[step.Identifier], "Version"), arguments);
            }

            _ = Call(builder, "Output", "result", result);
            var workerType = Find("MathBlocksCoreCLRWorker");
            var worker = workerType.GetConstructor([Find("MathBlockDomainOptions"), typeof(int)]) is { } constructor
                ? constructor.Invoke([null, 1])
                : Create("MathBlocksCoreCLRWorker", 1);
            var execute = worker.GetType().GetMethod("Execute")!;
            return Expression.Lambda<Func<object>>(Expression.Call(
                Expression.Constant(worker), execute,
                Expression.Constant(Call(builder, "Build")), Expression.Constant(named))).Compile();
        }

        // The cells of a program's result as bits, none where the result is invalid.
        internal int[] Bits(Step[] steps, MathBlockValue[] inputs)
        {
            var execution = Program(steps, inputs)();
            var results = (IEnumerable)(execution is IEnumerable enumerable ? enumerable : Property(execution, "Outputs"));
            var value = Property(results.Cast<object>().Single(), "Value");
            if (!(bool)Property(value, "IsValid"))
                return [];
            var kind = Property(Property(value, "Type"), "Kind").ToString();
            var read = string.Equals(kind, nameof(MathBlockValueKind.BooleanVector), StringComparison.Ordinal)
                ? "AsBooleanVector"
                : "AsVector";
            return ((IEnumerable)Call(value, read)).Cast<object>()
                .Select(cell => cell is float number ? BitConverter.SingleToInt32Bits(number) : Convert.ToInt32((bool)cell))
                .ToArray();
        }

        // A builder of this version with the inputs as its first nodes, and the inputs by name.
        private (object Builder, IDictionary Named, int[] Nodes) Begin(MathBlockValue[] inputs)
        {
            var named = (IDictionary)Activator.CreateInstance(
                typeof(Dictionary<,>).MakeGenericType(typeof(string), Find("MathBlockValue")), StringComparer.Ordinal)!;
            var builder = Create("MathBlockProgramBuilder", registry);
            var nodes = new int[inputs.Length];
            for (var index = 0; index < inputs.Length; index++)
            {
                var name = string.Create(CultureInfo.InvariantCulture, $"input-{index}");
                var value = Make(inputs[index]);
                named.Add(name, value);
                nodes[index] = (int)Call(builder, "Input", name, Property(value, "Type"));
            }

            return (builder, named, nodes);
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
