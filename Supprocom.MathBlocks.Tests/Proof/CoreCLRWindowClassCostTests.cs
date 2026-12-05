using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The CoreCLR cost of three window forms per input class, the counterpart of LaneWindowRouteTests' cost matrix on the CoreCLR route: window.vector.standardize@1,
/// window.path.maximum-relative-decline@1 and window.statistics.population-excess-kurtosis@1 at widths 3, 21 and 89 over 262,144 rows. The classes and their columns are the lane cost matrix's default
/// classes (the nine ProofSets classes including Spoof, SignedZeros and Ties); the operands are (x, width, fill 0) and the evaluation is the operation's EvaluateCoreCLR, the reference the lane parity Facts
/// compare against. Per cell: one warm-up, then the median of five timed runs. It reports and asserts only that every cell ran with a finite time above zero. The environment can change the matrix:
/// <c>MATHBLOCKS_WINDOW_FORMS</c> and <c>MATHBLOCKS_WINDOW_WIDTHS</c> (comma lists, as in the lane Facts, without quantile) and <c>MATHBLOCKS_CPU_CLASS_COST_TSV</c> (a file the TSV is also written to) and <c>MATHBLOCKS_CPU_CLASS_COST_ROUTE</c>: "value" (the default) times the contract's value overload, "span" times the allocation-free span overload
/// (EvaluateCoreCLR(ReadOnlySpan, Span, MathBlockDomainOptions)) that reaches the CoreCLR window kernels; the TSV names the route in its last column.
/// </summary>
public sealed class CoreCLRWindowClassCostTests
{
    private const string FormsVariable = "MATHBLOCKS_WINDOW_FORMS";
    private const string WidthsVariable = "MATHBLOCKS_WINDOW_WIDTHS";
    private const string TsvVariable = "MATHBLOCKS_CPU_CLASS_COST_TSV";
    private const string RouteVariable = "MATHBLOCKS_CPU_CLASS_COST_ROUTE";
    private const string ValueRoute = "value";
    private const string SpanRoute = "span";
    private const string QuantileIdentity = "window.vector.quantile@1";
    private const string Typical = "Typical";
    private const string BarRowsVariable = "MATHBLOCKS_CPU_WINDOW_COST_ROWS";
    private const string BarTsvVariable = "MATHBLOCKS_CPU_WINDOW_COST_TSV";
    private const string Spoof = "Spoof";
    private const double TypicalLimit = 2.0;
    private const int BarRounds = 5;
    private const int Rows = 262_144;
    private const int Runs = 5;

    private static readonly string[] DefaultForms =
    [
        "window.vector.standardize@1", "window.path.maximum-relative-decline@1", "window.statistics.population-excess-kurtosis@1"
    ];

    private static readonly int[] DefaultWidths = [3, 21, 89];

    // The lane cost matrix's default classes (LaneWindowRouteTests.BarClasses).
    private static readonly string[] Classes = [Typical, "Counts", "Extreme", "NearOverflow", "Subnormal", "Invalid", "DomainEdge", "Mixed", "Spoof", "SignedZeros", "Ties"];

    /// <summary>Times EvaluateCoreCLR of the three window forms per class and writes the per-class ns/row and its ratio to Typical; asserts only that every cell ran with a finite time above zero.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void CoreCLRWindowClassCostProfile()
    {
        var forms = ParseForms();
        var widths = ParseWidths();
        var route = ParseRoute();
        var span = string.Equals(route, SpanRoute, StringComparison.Ordinal);
        var output = span ? new float[Rows] : [];
        var domain = new MathBlockDomainOptions();
        var table = new StringBuilder("form\twidth\trows\tclass\tns_per_row\tratio_to_typical\troute\n");
        var expected = forms.Length * widths.Length * Classes.Length;
        var ran = 0;
        var bad = new List<string>();
        var perRow = new double[forms.Length * widths.Length * Classes.Length];
        var sink = 0;
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
        {
            var column = ClassColumn(Classes[classIndex]);
            for (var formIndex = 0; formIndex < forms.Length; formIndex++)
            {
                var operation = MathBlockCudaDeviceModule.GetOperation(forms[formIndex]);
                for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
                {
                    MathBlockValue[] inputs = [column, MathBlockValue.Scalar(widths[widthIndex]), MathBlockValue.Scalar(VectorBlockCalls.Fill)];
                    sink += Evaluate(operation, inputs, span, output, domain) ? 1 : 0;
                    var times = new double[Runs];
                    for (var run = 0; run < Runs; run++)
                    {
                        var start = Stopwatch.GetTimestamp();
                        sink += Evaluate(operation, inputs, span, output, domain) ? 1 : 0;
                        times[run] = Stopwatch.GetElapsedTime(start).TotalNanoseconds;
                    }

                    Array.Sort(times);
                    var value = times[Runs / 2] / Rows;
                    perRow[(((formIndex * widths.Length) + widthIndex) * Classes.Length) + classIndex] = value;
                    if (!double.IsFinite(value) || value <= 0)
                        bad.Add(string.Create(CultureInfo.InvariantCulture, $"{forms[formIndex]} width {widths[widthIndex]} class {Classes[classIndex]}: time {value}"));
                    ran++;
                }
            }
        }

        for (var formIndex = 0; formIndex < forms.Length; formIndex++)
        {
            for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
            {
                var typical = perRow[((formIndex * widths.Length) + widthIndex) * Classes.Length];
                for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
                {
                    var value = perRow[(((formIndex * widths.Length) + widthIndex) * Classes.Length) + classIndex];
                    table.Append(string.Create(CultureInfo.InvariantCulture, $"{forms[formIndex]}\t{widths[widthIndex]}\t{Rows}\t{Classes[classIndex]}\t{value:F3}\t{value / typical:F2}\t{route}\n"));
                }
            }
        }

        var text = table.ToString();
        Console.WriteLine(text);
        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"valid results {sink}"));
        var path = Environment.GetEnvironmentVariable(TsvVariable);
        if (!string.IsNullOrEmpty(path))
        {
            var folder = Path.GetDirectoryName(Path.GetFullPath(path));
            if (!string.IsNullOrEmpty(folder))
                Directory.CreateDirectory(folder);
            File.WriteAllText(path, text);
        }

        Assert.Empty(bad);
        Assert.Equal(expected, ran);
    }

    /// <summary>
    /// Gates the 15 Nov bar on the CoreCLR window-kernel route for every window form (Overwatch, 5 Dec): for each of the 27 window parity form ids (quantile at q = 0.25 and 0.75 as two forms) and each width,
    /// every one of the 11 lane cost classes costs at most twice Typical per row. Forms, classes and columns are the lane cost Fact's (LaneWindowRouteTests.AllForms, the BarClasses, ClassColumn); the route is the
    /// span overload by default and <c>MATHBLOCKS_CPU_CLASS_COST_ROUTE=value</c> switches to the value overload. One untimed warm-up pass runs over every form and width before any timing; then per form and width
    /// five rounds time every class once in a rotated order, and a class's time is the median of its five. The matrix comes from <c>MATHBLOCKS_WINDOW_FORMS</c>, <c>MATHBLOCKS_WINDOW_WIDTHS</c> (default 3,21,89) and
    /// <c>MATHBLOCKS_CPU_WINDOW_COST_ROWS</c> (default 262,144); the TSV is also written to the file in <c>MATHBLOCKS_CPU_WINDOW_COST_TSV</c>. A class may exceed 2.0 only through an entry of
    /// <see cref="Bounds"/> for its form and class, and every entry needs a reason; Spoof can never have one. Documented per-class bounds exist for the Subnormal class of 15 forms and the Extreme and Mixed classes of the zero-crossing count, where measurement showed a cause with no bit-exact fix (Overwatch, 5 Dec 2026).
    /// </summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void CoreCLRWindowRouteEveryClassCostsAtMostTwiceTypical()
    {
        foreach (var entry in Bounds)
        {
            if (string.Equals(entry.Class, Spoof, StringComparison.Ordinal))
                throw new InvalidOperationException("The bounds table lists Spoof for " + entry.Form + "; Spoof is always held to " + TypicalLimit.ToString("F1", CultureInfo.InvariantCulture));
            if (string.IsNullOrWhiteSpace(entry.Reason) || !(entry.Bound > 0))
                throw new InvalidOperationException("The bounds entry " + entry.Form + " " + entry.Class + " needs a positive bound and a reason");
        }

        var forms = BarForms();
        var widths = ParseWidths();
        var rows = BarRows();
        var route = string.IsNullOrEmpty(Environment.GetEnvironmentVariable(RouteVariable)) ? SpanRoute : ParseRoute();
        var span = string.Equals(route, SpanRoute, StringComparison.Ordinal);
        var output = span ? new float[rows] : [];
        var domain = new MathBlockDomainOptions();
        var columns = new MathBlockValue[Classes.Length];
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
            columns[classIndex] = ClassColumn(Classes[classIndex], rows);

        var sink = 0;
        for (var formIndex = 0; formIndex < forms.Length; formIndex++)
        {
            var operation = MathBlockCudaDeviceModule.GetOperation(forms[formIndex].Identity);
            for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
                sink += Evaluate(operation, BarInputs(forms[formIndex], columns[0], widths[widthIndex]), span, output, domain) ? 1 : 0;
        }

        var table = new StringBuilder("form\twidth\trows\tclass\tns_per_row\tratio_to_typical\tlimit\tpass\n");
        var failures = new List<string>();
        for (var formIndex = 0; formIndex < forms.Length; formIndex++)
        {
            var operation = MathBlockCudaDeviceModule.GetOperation(forms[formIndex].Identity);
            for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
            {
                var perRow = TimeClasses(operation, forms[formIndex], widths[widthIndex], columns, rows, span, output, domain, ref sink);
                ReportCell(forms[formIndex].Label, widths[widthIndex], rows, perRow, table, failures);
            }
        }

        var text = table.ToString();
        Console.WriteLine(text);
        for (var index = 0; index < failures.Count; index++)
            Console.WriteLine(failures[index]);
        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"route {route}, valid results {sink}"));
        var path = Environment.GetEnvironmentVariable(BarTsvVariable);
        if (!string.IsNullOrEmpty(path))
        {
            var folder = Path.GetDirectoryName(Path.GetFullPath(path));
            if (!string.IsNullOrEmpty(folder))
                Directory.CreateDirectory(folder);
            File.WriteAllText(path, text);
        }

        Assert.True(failures.Count == 0, string.Create(CultureInfo.InvariantCulture, $"{failures.Count} cells cost more than their limit times Typical on the {route} route"));
    }

    private const string SubnormalReason = "x86 subnormal assist: float adds, multiplies and divides with subnormal results take a microcode assist (about 20x per element for the compensated sum, 46x for division; CPU micro-benchmark 5 Dec 2026). The kernels re-sum each window, so the ratio grows with width toward the per-element penalty. No bit-exact faster path: pre-scaling changes the bits, and a branch-free select doesn't help. Measured max x 1.15 at widths 3/21/89.";

    private const string SignReason = "Random-sign classes cost more than the all-positive Typical class in the C# kernel (Math.Sign per element). Not reproduced in a C micro-benchmark, cause not established; a branch-free C# version is a 0.9.0 item. Measured max x 1.15.";

    // The bounds above 2.0 that Overwatch accepted on 5 Dec 2026 after a measured run, one per (form label, class). A form label is the identity, with ":q=0.25" or ":q=0.75" for quantile.
    private static readonly BoundEntry[] Bounds =
    [
        new("window.vector.l1-norm@1", "Subnormal", 24.5, SubnormalReason),
        new("window.vector.mean@1", "Subnormal", 22.7, SubnormalReason),
        new("window.vector.sum@1", "Subnormal", 21.5, SubnormalReason),
        new("window.path.maximum-relative-decline@1", "Subnormal", 14.4, SubnormalReason),
        new("window.statistics.population-excess-kurtosis@1", "Subnormal", 13.9, SubnormalReason),
        new("window.statistics.population-standard-deviation@1", "Subnormal", 13.5, SubnormalReason),
        new("window.statistics.sample-standard-deviation@1", "Subnormal", 12.2, SubnormalReason),
        new("window.statistics.population-skewness@1", "Subnormal", 9.2, SubnormalReason),
        new("window.vector.standardize@1", "Subnormal", 9.0, SubnormalReason),
        new("window.statistics.interquartile-range@1", "Subnormal", 4.3, SubnormalReason),
        new("window.path.zero-crossing-count@1", "Subnormal", 3.8, SubnormalReason),
        new("window.vector.quantile@1:q=0.25", "Subnormal", 3.7, SubnormalReason),
        new("window.vector.quantile@1:q=0.75", "Subnormal", 3.5, SubnormalReason),
        new("window.vector.median@1", "Subnormal", 2.5, SubnormalReason),
        new("window.statistics.median-absolute-deviation@1", "Subnormal", 2.2, SubnormalReason),
        new("window.path.zero-crossing-count@1", "Extreme", 3.9, SignReason),
        new("window.path.zero-crossing-count@1", "Mixed", 3.7, SignReason),
    ];

    private readonly record struct BoundEntry(string Form, string Class, double Bound, string Reason);

    private sealed record BarForm(string Identity, bool HasProbability, float Probability)
    {
        internal string Label => HasProbability ? string.Create(CultureInfo.InvariantCulture, $"{Identity}:q={Probability}") : Identity;
    }

    // Five rounds; each times every class once, starting at a class that moves by one per round. Returns the median ns/row per class.
    private static double[] TimeClasses(MathBlockCudaOperationContract operation, BarForm form, int width, MathBlockValue[] columns, int rows, bool span, float[] output, MathBlockDomainOptions domain, ref int sink)
    {
        var times = new double[Classes.Length][];
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
            times[classIndex] = new double[BarRounds];
        for (var round = 0; round < BarRounds; round++)
        {
            for (var step = 0; step < Classes.Length; step++)
            {
                var classIndex = (round + step) % Classes.Length;
                var inputs = BarInputs(form, columns[classIndex], width);
                var start = Stopwatch.GetTimestamp();
                sink += Evaluate(operation, inputs, span, output, domain) ? 1 : 0;
                times[classIndex][round] = Stopwatch.GetElapsedTime(start).TotalNanoseconds;
            }
        }

        var perRow = new double[Classes.Length];
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
        {
            Array.Sort(times[classIndex]);
            perRow[classIndex] = times[classIndex][BarRounds / 2] / rows;
        }

        return perRow;
    }

    private static void ReportCell(string form, int width, int rows, double[] perRow, StringBuilder table, List<string> failures)
    {
        var typical = perRow[0];
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
        {
            var limit = LimitOf(form, Classes[classIndex]);
            var ratio = perRow[classIndex] / typical;
            var pass = double.IsFinite(ratio) && perRow[classIndex] > 0 && ratio <= limit;
            table.Append(string.Create(CultureInfo.InvariantCulture, $"{form}\t{width}\t{rows}\t{Classes[classIndex]}\t{perRow[classIndex]:F3}\t{ratio:F2}\t{limit:F2}\t{(pass ? "pass" : "FAIL")}\n"));
            if (!pass)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"FAIL {form} width {width} class {Classes[classIndex]}: {perRow[classIndex]:F3} ns/row, Typical {typical:F3} ns/row, ratio {ratio:F2}, limit {limit:F2}"));
        }
    }

    private static double LimitOf(string form, string className)
    {
        for (var index = 0; index < Bounds.Length; index++)
        {
            if (string.Equals(Bounds[index].Form, form, StringComparison.Ordinal) && string.Equals(Bounds[index].Class, className, StringComparison.Ordinal))
                return Bounds[index].Bound;
        }

        return TypicalLimit;
    }

    // The operands the lane Facts build for the form: (x, [q,] width, fill 0).
    private static MathBlockValue[] BarInputs(BarForm form, MathBlockValue column, int width) =>
        form.HasProbability
            ? [column, MathBlockValue.Scalar(form.Probability), MathBlockValue.Scalar(width), MathBlockValue.Scalar(VectorBlockCalls.Fill)]
            : [column, MathBlockValue.Scalar(width), MathBlockValue.Scalar(VectorBlockCalls.Fill)];

    // The lane Facts' form list and parsing: MATHBLOCKS_WINDOW_FORMS or the 27 parity identities, with quantile at 0.25 and 0.75; the two expensive forms are refused.
    private static BarForm[] BarForms()
    {
        var text = Environment.GetEnvironmentVariable(FormsVariable);
        var identities = text is null ? LaneWindowRouteTests.AllForms : text.Split(',', StringSplitOptions.TrimEntries);
        var forms = new List<BarForm>();
        for (var index = 0; index < identities.Length; index++)
        {
            if (Array.IndexOf(identities, identities[index]) != index)
                throw new InvalidOperationException(FormsVariable + " names \"" + identities[index] + "\" twice");
            _ = MathBlockCudaDeviceModule.GetOperation(identities[index]);
            if (identities[index].StartsWith("window.", StringComparison.Ordinal) && !string.Equals(identities[index], "window.statistics.pseudomedian@1", StringComparison.Ordinal) && !string.Equals(identities[index], "window.vector.rank@1", StringComparison.Ordinal))
            {
                if (string.Equals(identities[index], QuantileIdentity, StringComparison.Ordinal))
                {
                    forms.Add(new BarForm(identities[index], true, 0.25f));
                    forms.Add(new BarForm(identities[index], true, 0.75f));
                }
                else
                {
                    forms.Add(new BarForm(identities[index], false, 0f));
                }
            }
            else
            {
                throw new InvalidOperationException(FormsVariable + " names \"" + identities[index] + "\", which is not one of the window parity forms");
            }
        }

        return [.. forms];
    }

    private static int BarRows()
    {
        var text = Environment.GetEnvironmentVariable(BarRowsVariable);
        if (string.IsNullOrEmpty(text))
            return Rows;
        if (!int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out var rows) || rows < 1)
            throw new InvalidOperationException(BarRowsVariable + " holds \"" + text + "\", which is not a positive integer");
        return rows;
    }

    // The column of a class at the rows, as the lane cost matrix builds it (LaneWindowRouteTests.BarColumn): the ProofSets classes (first operand cleaned of non-finite rows as the host does) and the
    // SignedZeros and Ties classes of ProductRouteBlocks.
    private static MathBlockValue ClassColumn(string className) => ClassColumn(className, Rows);

    private static MathBlockValue ClassColumn(string className, int rows)
    {
        if (string.Equals(className, ProductRouteBlocks.SignedZeros, StringComparison.Ordinal) || string.Equals(className, ProductRouteBlocks.Ties, StringComparison.Ordinal))
            return ProductRouteBlocks.Required("vector.add@1", className, rows)[0];
        var sets = ProofSets.ForRows(rows, includeSpoof: true);
        for (var index = 0; index < sets.Length; index++)
        {
            if (string.Equals(sets[index].Name, className, StringComparison.Ordinal))
                return MathBlockValue.Vector(VectorBlockCalls.Clean(sets[index].First), MathBlockUnit.Dimensionless);
        }

        throw new InvalidOperationException("The proof sets have no class " + className);
    }

    private static bool Evaluate(MathBlockCudaOperationContract operation, MathBlockValue[] inputs, bool span, float[] output, MathBlockDomainOptions domain) =>
        span ? operation.EvaluateCoreCLR(inputs, output, domain).IsValid : operation.EvaluateCoreCLR(inputs).IsValid;

    private static string ParseRoute()
    {
        var text = Environment.GetEnvironmentVariable(RouteVariable);
        if (string.IsNullOrEmpty(text) || string.Equals(text, ValueRoute, StringComparison.Ordinal))
            return ValueRoute;
        if (string.Equals(text, SpanRoute, StringComparison.Ordinal))
            return SpanRoute;
        throw new InvalidOperationException(RouteVariable + " holds \"" + text + "\"; it is \"" + ValueRoute + "\" or \"" + SpanRoute + "\"");
    }

    private static string[] ParseForms()
    {
        var text = Environment.GetEnvironmentVariable(FormsVariable);
        if (text is null)
            return DefaultForms;
        var items = text.Split(',', StringSplitOptions.TrimEntries);
        for (var index = 0; index < items.Length; index++)
        {
            if (string.Equals(items[index], QuantileIdentity, StringComparison.Ordinal))
                throw new InvalidOperationException(FormsVariable + " names the quantile form, which this profile does not run");
            if (Array.IndexOf(items, items[index]) != index)
                throw new InvalidOperationException(FormsVariable + " names \"" + items[index] + "\" twice");
            _ = MathBlockCudaDeviceModule.GetOperation(items[index]);
        }

        return items;
    }

    private static int[] ParseWidths()
    {
        var text = Environment.GetEnvironmentVariable(WidthsVariable);
        if (text is null)
            return DefaultWidths;
        var items = text.Split(',', StringSplitOptions.TrimEntries);
        var values = new int[items.Length];
        for (var index = 0; index < items.Length; index++)
        {
            if (!int.TryParse(items[index], NumberStyles.None, CultureInfo.InvariantCulture, out values[index]) || values[index] < 1)
                throw new InvalidOperationException(WidthsVariable + " holds \"" + items[index] + "\", which is not a positive integer");
        }

        return values;
    }
}
