using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The CoreCLR cost of the window forms per input class, the counterpart of LaneWindowRouteTests' cost matrix on the CoreCLR route. The classes and their columns are the lane cost matrix's default
/// classes (the nine ProofSets classes including Spoof, SignedZeros and Ties), and the evaluation is the operation's EvaluateCoreCLR, the reference the lane parity Facts compare against.
/// <c>MATHBLOCKS_WINDOW_FORMS</c> and <c>MATHBLOCKS_WINDOW_WIDTHS</c> (comma lists, as in the lane Facts) change the matrix, and <c>MATHBLOCKS_CPU_CLASS_COST_ROUTE</c> picks the route: "value" is the
/// contract's value overload, "span" the allocation-free span overload (EvaluateCoreCLR(ReadOnlySpan, Span, MathBlockDomainOptions)) that reaches the CoreCLR window kernels.
/// </summary>
[Collection("SerialTiming")]
public sealed class CoreCLRWindowClassCostTests
{
    private const string FormsVariable = "MATHBLOCKS_WINDOW_FORMS";
    private const string WidthsVariable = "MATHBLOCKS_WINDOW_WIDTHS";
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
    private const int TierPromotionCalls = 40;
    private const int TierPromotionRounds = 2;
    private const int TierPromotionMilliseconds = 250;
    private const int MinAdaptiveRows = 4_096;
    private const int MinWindowsMultiplier = 64;
    private const long TargetTypicalNanoseconds = 5_000_000L;

    private static readonly int[] DefaultWidths = [3, 21, 89];

    // The lane cost matrix's default classes (LaneWindowRouteTests.BarClasses).
    private static readonly string[] Classes = [Typical, "Counts", "Extreme", "NearOverflow", "Subnormal", "Invalid", "DomainEdge", "Mixed", "Spoof", "SignedZeros", "Ties"];

    /// <summary>
    /// Checks the per-class cost bar on the CoreCLR window-kernel route for every window form: for each of the 27 window parity form ids (quantile at q = 0.25 and 0.75 as two forms) and each width,
    /// every one of the 11 lane cost classes costs at most twice Typical per row. Forms, classes and columns are the lane cost Fact's (LaneWindowRouteTests.AllForms, the BarClasses, ClassColumn); the route is the
    /// span overload by default and <c>MATHBLOCKS_CPU_CLASS_COST_ROUTE=value</c> switches to the value overload. A Tier-1 JIT warm-up pass runs over every form, width and class before any timing; then per form and width
    /// five rounds time every class once in a rotated order using per-thread CPU time, and a class's time is the median of its five. The matrix comes from <c>MATHBLOCKS_WINDOW_FORMS</c>, <c>MATHBLOCKS_WINDOW_WIDTHS</c> (default 3,21,89) and
    /// <c>MATHBLOCKS_CPU_WINDOW_COST_ROWS</c> (when unset, each form and width picks the smallest power-of-two row count up to 262,144 at which Typical takes at least 5 ms of thread CPU time, shared identically across all 11 classes); the TSV is also written to the file in <c>MATHBLOCKS_CPU_WINDOW_COST_TSV</c>. A class may exceed 2.0 only through an entry of
    /// <see cref="Bounds"/> for its form and class, and every entry needs a reason; Spoof can never have one. Documented per-class bounds exist for the Subnormal class of 14 forms, where x86 subnormal assist causes a slowdown with no bit-exact faster path. Nine of those forms (the O(w) window sums, deviations and moments) are bounded only for w &lt;= 256 on Subnormal, because their Subnormal per-element cost still rises with width; a wider measured cell fails.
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
        var explicitRows = ExplicitBarRows();
        var maxRows = explicitRows ?? Rows;
        var maxWidth = widths[0];
        for (var index = 1; index < widths.Length; index++)
            maxWidth = Math.Max(maxWidth, widths[index]);
        var warmRows = Math.Max(256, 2 * maxWidth);
        var route = string.IsNullOrEmpty(Environment.GetEnvironmentVariable(RouteVariable)) ? SpanRoute : ParseRoute();
        var span = string.Equals(route, SpanRoute, StringComparison.Ordinal);
        var output = span ? new float[Math.Max(maxRows, warmRows)] : [];
        var domain = new MathBlockDomainOptions();
        var fullColumns = BuildColumns(maxRows);
        var columnsByRows = new Dictionary<int, MathBlockValue[]> { [maxRows] = fullColumns };
        var warmColumns = warmRows <= maxRows ? ColumnsFor(warmRows, fullColumns, columnsByRows) : BuildColumns(warmRows);

        var sink = WarmUpTier1(forms, widths, warmColumns, warmRows, span, output, domain);

        var table = new StringBuilder("form\twidth\trows\tclass\tns_per_row\tratio_to_typical\tlimit\tpass\n");
        var failures = new List<string>();
        for (var formIndex = 0; formIndex < forms.Length; formIndex++)
        {
            var operation = MathBlockCudaDeviceModule.GetOperation(forms[formIndex].Identity);
            for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
            {
                var width = widths[widthIndex];
                var cellRows = explicitRows ?? ChooseCellRows(operation, forms[formIndex], width, maxRows, fullColumns, columnsByRows, span, output, domain, ref sink);
                var cellColumns = ColumnsFor(cellRows, fullColumns, columnsByRows);
                var perRow = TimeClasses(operation, forms[formIndex], width, cellColumns, cellRows, span, output, domain, ref sink);
                ReportCell(forms[formIndex].Label, width, cellRows, perRow, table, failures);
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

    private const string SubnormalReason = "x86 subnormal assist: float adds, multiplies and divides with subnormal results take a microcode assist (about 20x per element for the compensated sum, 46x for division; measured by CPU micro-benchmark). The kernels re-sum each window, so the ratio grows with width toward the per-element penalty. No bit-exact faster path: pre-scaling changes the bits, and a branch-free select doesn't help. Measured max x 1.15 at widths 3/21/89.";

    private const string SubnormalWidthReason = "x86 subnormal assist on the compensated per-window sums (re-summed per window, O(w)). Bound = 1.15 x the largest measured ratio over w3/21/89/256. Bounded for w <= 256 only: the Subnormal per-element cost still rises with width (sum: 18.5 / 25.8 / 30.6 ns per element at w21 / 89 / 256; linear-fit residuals over w21-256 up to 29%), so it isn't saturated at w256. Typical is linear in w within 20%. No bit-exact faster path (pre-scaling changes the bits; a branch-free select doesn't help). Widening the range requires re-measuring at wider widths.";

    // Documented per-class bounds above 2.0, one per (form label, class). A form label is the identity, with ":q=0.25" or ":q=0.75" for quantile.
    private static readonly BoundEntry[] Bounds =
    [
        new("window.vector.l1-norm@1", "Subnormal", 33.0, SubnormalWidthReason, 256),
        new("window.vector.mean@1", "Subnormal", 28.3, SubnormalWidthReason, 256),
        new("window.vector.sum@1", "Subnormal", 27.5, SubnormalWidthReason, 256),
        new("window.path.maximum-relative-decline@1", "Subnormal", 15.5, SubnormalWidthReason, 256),
        new("window.statistics.population-excess-kurtosis@1", "Subnormal", 16.7, SubnormalWidthReason, 256),
        new("window.statistics.population-standard-deviation@1", "Subnormal", 16.1, SubnormalWidthReason, 256),
        new("window.statistics.sample-standard-deviation@1", "Subnormal", 15.9, SubnormalWidthReason, 256),
        new("window.statistics.population-skewness@1", "Subnormal", 15.0, SubnormalWidthReason, 256),
        new("window.vector.standardize@1", "Subnormal", 12.2, SubnormalWidthReason, 256),
        new("window.statistics.interquartile-range@1", "Subnormal", 4.3, SubnormalReason, int.MaxValue),
        new("window.vector.quantile@1:q=0.25", "Subnormal", 3.7, SubnormalReason, int.MaxValue),
        new("window.vector.quantile@1:q=0.75", "Subnormal", 3.5, SubnormalReason, int.MaxValue),
        new("window.vector.median@1", "Subnormal", 2.5, SubnormalReason, int.MaxValue),
        new("window.statistics.median-absolute-deviation@1", "Subnormal", 2.2, SubnormalReason, int.MaxValue),
    ];

    private readonly record struct BoundEntry(string Form, string Class, double Bound, string Reason, int MaxWidth);

    private sealed record BarForm(string Identity, bool HasProbability, float Probability)
    {
        internal string Label => HasProbability ? string.Create(CultureInfo.InvariantCulture, $"{Identity}:q={Probability}") : Identity;
    }

    private static int WarmUpTier1(
        BarForm[] forms,
        int[] widths,
        MathBlockValue[] warmColumns,
        int warmRows,
        bool span,
        float[] output,
        MathBlockDomainOptions domain)
    {
        var sink = 0;
        var operations = new MathBlockCudaOperationContract[forms.Length];
        for (var formIndex = 0; formIndex < forms.Length; formIndex++)
            operations[formIndex] = MathBlockCudaDeviceModule.GetOperation(forms[formIndex].Identity);
        for (var round = 0; round < TierPromotionRounds; round++)
        {
            for (var call = 0; call < TierPromotionCalls; call++)
            {
                var column = warmColumns[call % warmColumns.Length];
                for (var formIndex = 0; formIndex < forms.Length; formIndex++)
                {
                    var operation = operations[formIndex];
                    for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
                        sink += Evaluate(operation, BarInputs(forms[formIndex], column, widths[widthIndex]), span, output, warmRows, domain) ? 1 : 0;
                }
            }

            Thread.Sleep(TierPromotionMilliseconds);
        }

        return sink;
    }

    private static int ChooseCellRows(
        MathBlockCudaOperationContract operation,
        BarForm form,
        int width,
        int maxRows,
        MathBlockValue[] fullColumns,
        Dictionary<int, MathBlockValue[]> columnsByRows,
        bool span,
        float[] output,
        MathBlockDomainOptions domain,
        ref int sink)
    {
        var cellRows = InitialAdaptiveRows(width, maxRows);
        while (cellRows < maxRows)
        {
            var probeColumns = ColumnsFor(cellRows, fullColumns, columnsByRows);
            var inputs = BarInputs(form, probeColumns[0], width);
            var started = MathBlockWindowCostBarTests.ThreadNanoseconds();
            sink += Evaluate(operation, inputs, span, output, cellRows, domain) ? 1 : 0;
            if (MathBlockWindowCostBarTests.ThreadNanoseconds() - started >= TargetTypicalNanoseconds)
                return cellRows;
            cellRows = Math.Min(maxRows, cellRows * 2);
        }

        return maxRows;
    }

    private static int InitialAdaptiveRows(int width, int maxRows)
    {
        var cellRows = MinAdaptiveRows;
        var minimum = (long)width * MinWindowsMultiplier;
        while (cellRows < minimum && cellRows < maxRows)
            cellRows = cellRows > maxRows / 2 ? maxRows : cellRows * 2;
        return Math.Min(cellRows, maxRows);
    }

    // Five rounds; each times every class once, starting at a class that moves by one per round. Returns the median ns/row per class.
    private static double[] TimeClasses(MathBlockCudaOperationContract operation, BarForm form, int width, MathBlockValue[] columns, int rows, bool span, float[] output, MathBlockDomainOptions domain, ref int sink)
    {
        var inputsByClass = new MathBlockValue[Classes.Length][];
        var times = new double[Classes.Length][];
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
        {
            inputsByClass[classIndex] = BarInputs(form, columns[classIndex], width);
            times[classIndex] = new double[BarRounds];
        }

        for (var round = 0; round < BarRounds; round++)
        {
            for (var step = 0; step < Classes.Length; step++)
            {
                var classIndex = (round + step) % Classes.Length;
                var start = MathBlockWindowCostBarTests.ThreadNanoseconds();
                sink += Evaluate(operation, inputsByClass[classIndex], span, output, rows, domain) ? 1 : 0;
                times[classIndex][round] = MathBlockWindowCostBarTests.ThreadNanoseconds() - start;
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
            if (width > MaxWidthOf(form, Classes[classIndex]))
            {
                table.Append(string.Create(CultureInfo.InvariantCulture, $"{form}\t{width}\t{rows}\t{Classes[classIndex]}\t{perRow[classIndex]:F3}\tn/a\t{limit:F2}\tFAIL\n"));
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"FAIL {form} {Classes[classIndex]}: no cost bound beyond w{MaxWidthOf(form, Classes[classIndex])} (bounded range w <= {MaxWidthOf(form, Classes[classIndex])}), measured width {width}"));
                continue;
            }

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

    private static int MaxWidthOf(string form, string className)
    {
        for (var index = 0; index < Bounds.Length; index++)
        {
            if (string.Equals(Bounds[index].Form, form, StringComparison.Ordinal) && string.Equals(Bounds[index].Class, className, StringComparison.Ordinal))
                return Bounds[index].MaxWidth;
        }

        return int.MaxValue;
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
            if (identities[index].StartsWith("window.", StringComparison.Ordinal))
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

    private static int? ExplicitBarRows()
    {
        var text = Environment.GetEnvironmentVariable(BarRowsVariable);
        if (string.IsNullOrEmpty(text))
            return null;
        if (!int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out var rows) || rows < 1)
            throw new InvalidOperationException(BarRowsVariable + " holds \"" + text + "\", which is not a positive integer");
        return rows;
    }

    // Builds every class column once at the given row count so ProofSets.ForRows is generated a single time.
    private static MathBlockValue[] BuildColumns(int rows)
    {
        var sets = ProofSets.ForRows(rows, includeSpoof: true);
        var columns = new MathBlockValue[Classes.Length];
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
            columns[classIndex] = ClassColumn(Classes[classIndex], rows, sets);
        return columns;
    }

    private static MathBlockValue[] ColumnsFor(int rows, MathBlockValue[] fullColumns, Dictionary<int, MathBlockValue[]> cache)
    {
        if (cache.TryGetValue(rows, out var existing))
            return existing;
        var sliced = new MathBlockValue[fullColumns.Length];
        for (var classIndex = 0; classIndex < fullColumns.Length; classIndex++)
            sliced[classIndex] = MathBlockValue.Vector(fullColumns[classIndex].AsVector().ToArray().AsSpan(0, rows).ToArray(), MathBlockUnit.Dimensionless);
        cache[rows] = sliced;
        return sliced;
    }

    // The column of a class at the rows, as the lane cost matrix builds it (LaneWindowRouteTests.BarColumn): the ProofSets classes (first operand cleaned of non-finite rows as the host does) and the
    // SignedZeros and Ties classes of ProductRouteBlocks.
    private static MathBlockValue ClassColumn(string className, int rows, ProofSet[] sets)
    {
        if (string.Equals(className, ProductRouteBlocks.SignedZeros, StringComparison.Ordinal) || string.Equals(className, ProductRouteBlocks.Ties, StringComparison.Ordinal))
            return ProductRouteBlocks.Required("vector.add@1", className, rows)[0];
        for (var index = 0; index < sets.Length; index++)
        {
            if (string.Equals(sets[index].Name, className, StringComparison.Ordinal))
                return MathBlockValue.Vector(VectorBlockCalls.Clean(sets[index].First), MathBlockUnit.Dimensionless);
        }

        throw new InvalidOperationException("The proof sets have no class " + className);
    }

    private static bool Evaluate(MathBlockCudaOperationContract operation, MathBlockValue[] inputs, bool span, float[] output, int rows, MathBlockDomainOptions domain) =>
        span ? operation.EvaluateCoreCLR(inputs, output.AsSpan(0, rows), domain).IsValid : operation.EvaluateCoreCLR(inputs).IsValid;

    private static string ParseRoute()
    {
        var text = Environment.GetEnvironmentVariable(RouteVariable);
        if (string.IsNullOrEmpty(text) || string.Equals(text, ValueRoute, StringComparison.Ordinal))
            return ValueRoute;
        if (string.Equals(text, SpanRoute, StringComparison.Ordinal))
            return SpanRoute;
        throw new InvalidOperationException(RouteVariable + " holds \"" + text + "\"; it is \"" + ValueRoute + "\" or \"" + SpanRoute + "\"");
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
