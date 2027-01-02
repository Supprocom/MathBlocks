using System.Globalization;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// What window.path.zero-crossing-count@1 does with a window that holds a row that is not finite, through the public routes. The public vector factory refuses a row that is not finite, so a CoreCLR
/// operand with such a row is an invalid vector, and the question is whether the form's CoreCLR kernel can ever see the row (and throw) from a public entry, and whether CUDA gives the same validity and
/// values. The series is seeded and in memory (300 rows, mixed signs); the bad row is a NaN, +inf or -inf at row 150, and a NaN at the first and the last row. The CUDA routes write the raw value into the
/// device operand (lane route) or produce it on the device by a division (graph route), as the other non-finite proofs do.
/// </summary>
[Collection("CudaCard")]
public sealed class ZeroCrossingNonFiniteRouteTests
{
    private const string Form = "window.path.zero-crossing-count@1";
    private const string Validity = "window-valid.path.zero-crossing-count@1";
    private const int Rows = 300;
    private const int Width = 21;
    private const float Fill = 0f;
    private const int BlockSize = 128;
    private const int Seed = 20251205;
    private const int ShownDifferences = 5;

    private static readonly Func<MathBlockValue, string, IReadOnlyList<int>, float, IReadOnlyList<MathBlockValue>> EvaluateWindowBatch =
        typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.MathBlocksWindowBatch", throwOnError: true)!
            .GetMethod(
                "Evaluate",
                BindingFlags.Public | BindingFlags.Static,
                [typeof(MathBlockValue), typeof(string), typeof(IReadOnlyList<int>), typeof(float)])!
            .CreateDelegate<Func<MathBlockValue, string, IReadOnlyList<int>, float, IReadOnlyList<MathBlockValue>>>();

    private static readonly Case[] Cases =
    [
        new("control", -1, 0f),
        new("NaN@150", 150, float.NaN),
        new("+inf@150", 150, float.PositiveInfinity),
        new("-inf@150", 150, float.NegativeInfinity),
        new("NaN@0", 0, float.NaN),
        new("NaN@last", Rows - 1, float.NaN)
    ];

    private static readonly int[] ProbeRows = [0, 1, 149, 150, 151, Rows - 2, Rows - 1];

    /// <summary>Verifies no exception escapes the value, span and batch CoreCLR routes for a window with a row that is not finite, and that the routes agree bit for bit.</summary>
    [Fact]
    public void ZeroCrossingWindowWithANaNRowOnTheCoreCLRRoutes()
    {
        var clean = Series();
        var column = MathBlockValue.Vector(clean, MathBlockUnit.Dimensionless);
        var failures = new List<string>();
        for (var index = 0; index < Cases.Length; index++)
        {
            var bad = Cases[index];
            var input = OperandOf(column, clean, bad);
            Say($"case {bad.Name}: operand IsValid={input.IsValid}");
            var value = ValueRoute(input);
            var span = SpanRoute(input);
            var batch = BatchRoute(input);
            Say("  " + Summary(value));
            Say("  " + Summary(span));
            Say("  " + Summary(batch));
            AddAll(failures, bad.Name + " value route against span route", Differences(value, span, "value", "span"));
            AddAll(failures, bad.Name + " exceptions", Escapes(value, span));
            if (bad.Row < 0)
                CheckBatchRefuses(batch, failures);
            if (bad.Row < 0 && !value.FormValid)
                failures.Add("control: the clean series gave an invalid form result on the value route");
        }

        Assert.True(failures.Count == 0, "CoreCLR routes: " + failures.Count.ToString(CultureInfo.InvariantCulture) + " problem(s):\n" + string.Join('\n', failures));
    }

    /// <summary>Verifies CUDA gives the validity and bits of CoreCLR for a window with a row that is not finite, on the lane route and the graph route.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void ZeroCrossingWindowWithANaNRowMatchesCoreCLROnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var clean = Series();
        var column = MathBlockValue.Vector(clean, MathBlockUnit.Dimensionless);
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        for (var index = 0; index < Cases.Length; index++)
            CheckCase(device, column, clean, Cases[index], failures);
        Assert.True(failures.Count == 0, "CUDA against CoreCLR: " + failures.Count.ToString(CultureInfo.InvariantCulture) + " problem(s):\n" + string.Join('\n', failures));
    }

    private static void CheckCase(VectorBlockDevice device, MathBlockValue column, float[] clean, Case bad, List<string> failures)
    {
        var expected = ValueRoute(OperandOf(column, clean, bad));
        var lane = Guarded("lane", () => LaneRoute(device, column, bad));
        var graph = Guarded("graph", () => GraphRoute(column, clean, bad));
        Say($"case {bad.Name}");
        Say("  " + Summary(expected));
        Say("  " + Summary(lane));
        Say("  " + Summary(graph));
        AddAll(failures, bad.Name + " lane route", Differences(expected, lane, "CoreCLR", "CUDA"));
        AddAll(failures, bad.Name + " graph route", Differences(expected, graph, "CoreCLR", "CUDA"));
    }

    // ---- inputs ----

    private static float[] Series()
    {
        var random = new Random(Seed);
        var values = new float[Rows];
        for (var row = 0; row < values.Length; row++)
            values[row] = (random.NextSingle() - 0.5f) * 200f;
        return values;
    }

    // The CoreCLR operand of a case: the public factory is asked for the vector (and what it does is recorded); a vector it refuses is the invalid vector of the same type.
    private static MathBlockValue OperandOf(MathBlockValue column, float[] clean, Case bad)
    {
        if (bad.Row < 0)
            return column;
        var poisoned = (float[])clean.Clone();
        poisoned[bad.Row] = bad.Value;
        try
        {
            var made = MathBlockValue.Vector(poisoned, MathBlockUnit.Dimensionless);
            Say($"factory MathBlockValue.Vector with {bad.Name}: returned IsValid={made.IsValid}");
            return made;
        }
        catch (ArgumentException exception)
        {
            Say($"factory MathBlockValue.Vector with {bad.Name}: threw {exception.GetType().Name}: {exception.Message}");
            return MathBlockValue.Invalid(column.Type, "A row is not finite.");
        }
    }

    private static MathBlockValue[] FormOperands(MathBlockValue series) => [series, MathBlockValue.Scalar(Width), MathBlockValue.Scalar(Fill)];

    private static MathBlockValue[] ValidityOperands(MathBlockValue series) => [series, MathBlockValue.Scalar(Width)];

    // ---- CoreCLR routes ----

    private static Outcome ValueRoute(MathBlockValue series) =>
        Guarded("value", () => ValueCore(series));

    private static Outcome ValueCore(MathBlockValue series)
    {
        {
            var form = MathBlockCudaDeviceModule.GetOperation(Form).EvaluateCoreCLR(FormOperands(series));
            var flags = MathBlockCudaDeviceModule.GetOperation(Validity).EvaluateCoreCLR(ValidityOperands(series));
            return Outcome.From("value", form, flags);
        }
    }

    private static Outcome SpanRoute(MathBlockValue series) =>
        Guarded("span", () => SpanCore(series));

    private static Outcome SpanCore(MathBlockValue series)
    {
        {
            var formOutput = new float[Rows];
            var flagOutput = new float[Rows];
            var form = MathBlockCudaDeviceModule.GetOperation(Form).EvaluateCoreCLR(FormOperands(series), formOutput, MathBlockDomainOptions.Default);
            var flags = MathBlockCudaDeviceModule.GetOperation(Validity).EvaluateCoreCLR(ValidityOperands(series), flagOutput, MathBlockDomainOptions.Default);
            var values = form.IsValid ? formOutput[..form.Rows] : [];
            var marks = flags.IsValid ? Array.ConvertAll(flagOutput[..flags.Rows], flag => flag != 0f) : [];
            return new Outcome("span", null, form.IsValid, values, flags.IsValid, marks);
        }
    }

    private static Outcome BatchRoute(MathBlockValue series) =>
        Guarded("batch", () => BatchCore(series));

    private static Outcome BatchCore(MathBlockValue series)
    {
        {
            var form = EvaluateWindowBatch(series, Form, [Width], Fill)[0];
            return Outcome.From("batch", form, null);
        }
    }

    // ---- CUDA routes ----

    private static Outcome Guarded(string route, Func<Outcome> run)
    {
        Outcome? outcome = null;
        var exception = Record.Exception(() => outcome = run());
        return exception is null && outcome is not null ? outcome : Outcome.Threw(route, exception ?? new InvalidOperationException("The route gave no outcome."));
    }

    private static Outcome LaneRoute(VectorBlockDevice device, MathBlockValue column, Case bad)
    {
        var call = new VectorBlockCall(Form, "lane", Form, 1f, 0f, [Form, Validity], 2);
        MathBlockValue[][] inputs = [FormOperands(column), ValidityOperands(column)];
        using var run = new VectorBlockRun(device, call, inputs);
        if (bad.Row >= 0)
        {
            run.SetInputRow(0, 0, bad.Row, bad.Value);
            run.SetInputRow(1, 0, bad.Row, bad.Value);
        }

        using var grid = new LaneGrid(device, [run], call.Contracts.Length, BlockSize);
        grid.Execute();
        var actual = run.Download();
        return Outcome.From("lane", actual[0], actual[1]);
    }

    // The public program: series / divisor feeds the window node, so the device itself produces the row (0 / 0 is NaN, +-1 / 0 is +-inf) the way the chained product-route proof does.
    private static Outcome GraphRoute(MathBlockValue column, float[] clean, Case bad)
    {
        var ones = new float[Rows];
        Array.Fill(ones, 1f);
        var divisor = MathBlockValue.Vector(ones, MathBlockUnit.Dimensionless);
        var fill = MathBlockValue.Scalar(Fill);
        var contract = MathBlockCudaDeviceModule.GetOperation(Form);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var quotient = builder.Apply("vector.divide", 1, builder.Input("series", column.Type), builder.Input("divisor", divisor.Type));
        builder.Output("result", builder.Apply(contract.Identifier, contract.Version, quotient, builder.Constant(MathBlockValue.Scalar(Width)), builder.Input("fill", fill.Type)));
        var program = builder.Build();
        var prototype = Named(column, divisor, fill);
        var numerator = (float[])clean.Clone();
        var denominator = (float[])ones.Clone();
        if (bad.Row >= 0)
        {
            numerator[bad.Row] = float.IsNaN(bad.Value) ? 0f : MathF.Sign(bad.Value);
            denominator[bad.Row] = 0f;
        }

        var named = Named(MathBlockValue.Vector(numerator, MathBlockUnit.Dimensionless), MathBlockValue.Vector(denominator, MathBlockUnit.Dimensionless), fill);
        var onCoreCLR = program.Evaluate(named)["result"];
        Say($"  graph route on CoreCLR (program.Evaluate): valid={onCoreCLR.IsValid}");
        return Outcome.From("graph", MathBlockCudaHarness.Execute(program, named)["result"], null);
    }

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue series, MathBlockValue divisor, MathBlockValue fill) =>
        new(StringComparer.Ordinal) { ["series"] = series, ["divisor"] = divisor, ["fill"] = fill };

    // ---- comparison and report ----

    // The window batch takes only the forms its eligibility gate lists; zero-crossing is not one, so it refuses the clean control input with an ArgumentException (a recorded contract, outside the agreement checks).
    private static void CheckBatchRefuses(Outcome batch, List<string> failures)
    {
        if (batch.Error is null || !batch.Error.StartsWith(nameof(ArgumentException), StringComparison.Ordinal) || !batch.Error.Contains("not supported by the window batch", StringComparison.Ordinal))
            failures.Add("control: the window batch was expected to refuse the form with an ArgumentException (not supported by the window batch); it gave " + (batch.Error ?? "a result"));
    }

    private static List<string> Escapes(Outcome value, Outcome span)
    {
        var found = new List<string>();
        Outcome[] routes = [value, span];
        for (var index = 0; index < routes.Length; index++)
        {
            if (routes[index].Error is { } error)
                found.Add(routes[index].Route + " route threw " + error);
        }

        return found;
    }

    private static List<string> Differences(Outcome expected, Outcome actual, string expectedName, string actualName)
    {
        var found = new List<string>();
        if ((expected.Error is null) != (actual.Error is null))
        {
            found.Add($"{expectedName} {expected.Error ?? "no exception"}; {actualName} {actual.Error ?? "no exception"}");
            return found;
        }

        if (expected.Error is not null)
            return found;
        if (expected.FormValid != actual.FormValid)
            found.Add($"form validity: {expectedName} {expected.FormValid}, {actualName} {actual.FormValid}");
        else if (expected.FormValid)
            ValueDifferences(expected.Values, actual.Values, expectedName, actualName, found);
        if (expected.Flags is not null && actual.Flags is not null)
            FlagDifferences(expected, actual, expectedName, actualName, found);
        return found;
    }

    private static void ValueDifferences(float[] expected, float[] actual, string expectedName, string actualName, List<string> found)
    {
        if (expected.Length != actual.Length)
        {
            found.Add(string.Create(CultureInfo.InvariantCulture, $"row count: {expectedName} {expected.Length}, {actualName} {actual.Length}"));
            return;
        }

        for (var row = 0; row < expected.Length; row++)
        {
            if (BitConverter.SingleToInt32Bits(expected[row]) != BitConverter.SingleToInt32Bits(actual[row]))
                found.Add(string.Create(CultureInfo.InvariantCulture, $"row {row}: {expectedName} value {expected[row]:R} flag n/a, {actualName} value {actual[row]:R}"));
        }
    }

    private static void FlagDifferences(Outcome expected, Outcome actual, string expectedName, string actualName, List<string> found)
    {
        if (expected.FlagsValid != actual.FlagsValid)
        {
            found.Add($"flag validity: {expectedName} {expected.FlagsValid}, {actualName} {actual.FlagsValid}");
            return;
        }

        var left = expected.Flags ?? [];
        var right = actual.Flags ?? [];
        if (left.Length != right.Length)
        {
            found.Add(string.Create(CultureInfo.InvariantCulture, $"flag count: {expectedName} {left.Length}, {actualName} {right.Length}"));
            return;
        }

        for (var row = 0; row < left.Length; row++)
        {
            if (left[row] != right[row])
                found.Add(string.Create(CultureInfo.InvariantCulture, $"row {row}: {expectedName} flag {left[row]}, {actualName} flag {right[row]}"));
        }
    }

    private static void AddAll(List<string> failures, string label, List<string> found)
    {
        var shown = Math.Min(found.Count, ShownDifferences);
        for (var index = 0; index < shown; index++)
            failures.Add(label + ": " + found[index]);
        if (found.Count > shown)
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: {found.Count - shown} more difference(s)"));
    }

    private static string Summary(Outcome outcome)
    {
        if (outcome.Error is { } error)
            return $"{outcome.Route,-6} threw {error}";
        var probes = new string[ProbeRows.Length];
        for (var index = 0; index < probes.Length; index++)
        {
            var row = ProbeRows[index];
            probes[index] = row < outcome.Values.Length ? string.Create(CultureInfo.InvariantCulture, $"{row}:{outcome.Values[row]:R}") : row.ToString(CultureInfo.InvariantCulture) + ":-";
        }

        var flags = outcome.Flags is null
            ? "n/a"
            : outcome.FlagsValid
                ? string.Create(CultureInfo.InvariantCulture, $"valid, {outcome.Flags.Count(flag => !flag)} false of {outcome.Flags.Length}")
                : "invalid";
        return string.Create(CultureInfo.InvariantCulture, $"{outcome.Route,-6} no exception; form valid={outcome.FormValid} rows={outcome.Values.Length} values [{string.Join(' ', probes)}]; flags {flags}");
    }

    private static void Say(string line) => Console.WriteLine(line);

    private readonly record struct Case(string Name, int Row, float Value);

    // What one route gave: the exception that escaped (type and message), or the validity and rows of the form and of its validity sibling (Flags is null when the route has no sibling).
    private sealed record Outcome(string Route, string? Error, bool FormValid, float[] Values, bool FlagsValid, bool[]? Flags)
    {
        internal static Outcome Threw(string route, Exception exception) =>
            new(route, exception.GetType().Name + ": " + exception.Message, false, [], false, null);

        internal static Outcome From(string route, MathBlockValue form, MathBlockValue? flags) =>
            new(
                route,
                null,
                form.IsValid,
                form.IsValid ? form.AsVector().ToArray() : [],
                flags is { IsValid: true },
                flags is null ? null : flags.Value.IsValid ? flags.Value.AsBooleanVector().ToArray() : []);
    }
}
